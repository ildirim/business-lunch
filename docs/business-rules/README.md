# Business rules

MVP model: **Model A: subscription + restaurant-specific payout.** Users buy a plan. The plan grants
exactly the lunch menus assigned to it. The platform pays the restaurant the menu's fixed payout for
every completed redemption. **Model C: corporate subscriptions.** Membership, payment allocation and
billing accounts are implemented. Corporate invoicing itself is a future module.

Each rule lists where it is enforced (service or domain module, database, tests).

## Catalogue

| # | Rule | Enforcement |
| --- | --- | --- |
| R1 | A restaurant has many branches. Each branch belongs to exactly one restaurant | FK `restaurant_branches.restaurant_id` (required) |
| R2 | Each branch has its own address, coordinates, time zone, opening hours and lunch availability | DTO validation + CHECKs (coordinate ranges, lunch window, JSON array) |
| R3 | A branch has many menus. Menus and prices may differ between branches of one restaurant | Menus are per branch (`lunch_menus.branch_id`). Nothing is shared implicitly |
| R4 | Each menu has its own restaurant payout amount | `lunch_menus.restaurant_payout_amount` (required, ≥ 0) |
| R5 | A plan allows exactly the menus assigned to it (`subscription_plan_menus`) | `MenuPlanEligibilityService`. QR generation, scan and redemption all re-check it. A lower-tier plan cannot redeem a premium menu that isn't assigned (`MENU_NOT_IN_PLAN`, tested) |
| R6 | Only existing, `ACTIVE` menus of active branches and restaurants, in the plan's currency, can be assigned | `SubscriptionPlansService.attachMenus` (`MENUS_NOT_ELIGIBLE` lists each problem). A plan can only be active with at least one menu |
| R7 | Duration is any positive number of months. Expiry uses calendar months in UTC (Jan 31 + 1 month = Feb 28/29) | `computeSubscriptionPeriod` (`addCalendarMonths`), unit-tested for 1/3/6/7/12 months and month-end cases |
| R8 | A subscription is usable only while `ACTIVE` and `starts_at ≤ now < ends_at` | `SubscriptionEligibilityService`. Expiry is evaluated by time, so an elapsed subscription stops working even before the job marks it `EXPIRED` |
| R9 | Limits: daily, monthly, total, each nullable (= unlimited) | `RedemptionLimitsService` / `evaluateLunchLimits`. Snapshotted on the subscription at purchase |
| R10 | Only active, non-deleted plans can be purchased. One active subscription per user | `PLAN_NOT_AVAILABLE`, `SUBSCRIPTION_ALREADY_ACTIVE`. A new purchase supersedes an unfinished one |
| R11 | A paid subscription activates **only** from a verified payment confirmation | Provider webhook signature verification, amount and currency match, idempotent event processing. There is no client-side "paid" endpoint (tested) |
| R12 | B2C pays 100%. B2B allocation `USER_PAYS_100`, `SPLIT_50_50`, `COMPANY_PAYS_100` | `allocatePayment` + `CompanyEmployeesService.resolveFunding`. CHECK `user_contribution + company_contribution = total_price` |
| R13 | Users join a company only via an invitation sent to their email by a verified company | Hashed single-use code with expiry, email must match (`INVALID_INVITATION`). A company id is never accepted from clients |
| R14 | Every redemption is immutable and traceable | DB trigger, unique QR token, snapshots, transaction reference, audit log entry |
| R15 | Payouts use the snapshot taken at redemption. Cancelled redemptions are never payable | `payoutSnapshot`, `calculateSettlementTotals`, settlement SQL filters `status = 'COMPLETED'` |
| R16 | A redemption is settled at most once | Conditional claim `WHERE settlement_id IS NULL` (tested with concurrent generation) |

## Subscription purchase

1. Lock per user. Check that the plan is purchasable and that there is no active subscription. Cancel any older pending purchase.
2. Resolve funding. B2C, or B2B whose membership or company is inactive: `USER_PAYS_100`. Otherwise the employee override, then the company default. Company-funded types need an active billing account.
3. Promo code (optional), under a row lock: active, inside `[starts_at, expires_at)`, plan applicable, currency, `min_purchase_amount ≤ price`, total usage below `max_total_usage`, user usages below `per_user_limit`. The discount is percentage or fixed, rounded half-up to cents and never above the price. The usage is **reserved** (`usage_count + 1`).
4. `total = price − discount` is split. COMPANY share → allocation `INVOICE_PENDING` with the billing reference. USER share → `payments` row (`PENDING`) and allocation `PENDING`, then the charge is opened with the provider after commit.
5. Nothing for the user to pay → activate immediately. Otherwise wait for the webhook.
6. `payment.succeeded` (signature valid, amount and currency equal) → payment `SUCCEEDED`, allocation `PAID`, subscription `ACTIVE` from now for `duration_months` calendar months, promo usage `CONFIRMED`. If the subscription can no longer start, the payment is flagged `payment.requires_refund` in the audit log.
7. `payment.failed`, provider error, amount mismatch, or `PAYMENT_PENDING_TTL_MINUTES` without payment → subscription `CANCELLED`, allocations cancelled, promo usage `RELEASED` (`usage_count − 1`).
8. `refund.succeeded` → `PARTIALLY_REFUNDED` or `REFUNDED`. A full refund cancels the subscription.

| Allocation | Company | User |
| --- | --- | --- |
| `USER_PAYS_100` | 0 | total |
| `SPLIT_50_50` | round_half_up(total / 2) (gets the odd cent) | total − company |
| `COMPANY_PAYS_100` | total | 0 |

## QR codes and fraud prevention

**Token.** `BLQR.<base64url payload>.<base64url HMAC-SHA256>`. The payload is `{v, tid, n, exp}`: token id, 24-byte random nonce, expiry. Only `sha256(nonce)` is stored. Validity is **exactly 30 seconds** (`QR_TOKEN_TTL_SECONDS`, no grace period). Generating a new code revokes the previous one.

**Generation requires** (in this order):

1. **Device:** the session is bound to the user's single active device, `X-Device-Id` matches, and `X-Device-Secret` hashes to the stored secret. A device id alone proves nothing.
2. Active subscription.
3. The menu exists and is served at the chosen branch.
4. The menu is in the plan.
5. Availability now, in the branch time zone: restaurant, branch and menu active; lunch offered; weekday in `available_days`; local time inside both the menu window and the branch lunch window; date inside the menu's validity.
6. **Geofence:** see below.
7. Daily, monthly and total limits.

**Scan** (staff, step 1):

1. Scanner device = the device the staff member signed in on.
2. The branch is one of the staff member's branches (`BRANCH_NOT_AUTHORIZED`).
3. Signature valid (forged codes are audited).
4. Not expired.
5. Token known in Redis with a matching nonce, state `ISSUED`. Used codes return `QR_ALREADY_USED` and codes being redeemed return `QR_ALREADY_SCANNED`.
6. The code was issued for this branch (`QR_BRANCH_MISMATCH`, audited).
7. The scanner location is inside the geofence.
8. The subscription is still active, the menu still in the plan and available, limits not reached, and the customer account is active.

Then an atomic Redis transition `ISSUED → SCANNED` opens a 60-second verification window that only this staff member can confirm.

**Confirm** (staff, step 2): an atomic Redis transition `SCANNED → REDEEMING` (one winner), then one DB transaction:

1. Lock the subscription row.
2. Re-check every rule and recount limits.
3. Mark the token `REDEEMED` (conditional).
4. Insert the immutable redemption with snapshots and an audit entry.

Success → `REDEEMED`. Failure → `FAILED` (the code can't be reused).

**Idempotent confirmation.** If the same staff member repeats a confirmation with the same `verificationId` (for example after losing the response), the API returns the original redemption with `replayed: true`. It writes nothing new. While the first attempt is still running, the repeat gets `409 REDEMPTION_IN_PROGRESS`. Anyone else presenting the verification gets `QR_ALREADY_USED`.

**Scan log and suspicious activity.**
* Every partner scan and confirmation attempt is stored in the append-only `qr_scan_attempts` table: outcome, error code, token, staff member, branch and branch-local date. It feeds the partner dashboard (successful and failed scans, codes waiting for confirmation) and fraud review.
* Five rejected scans by one staff member within five minutes add a `qr.suspicious_scan_activity` audit entry.
* Forged codes are always audited (`qr.forged_code_scanned`), and so are wrong-branch scans (`qr.wrong_branch_scan`).

**Geolocation** (risk control, not proof of presence; see [limitations](../security/README.md#geolocation-what-it-does-and-what-it-cannot-do)), checked server-side with the haversine formula:

| Check | Default | Code |
| --- | --- | --- |
| Distance to branch | ≤ 200 m | `LOCATION_OUT_OF_RANGE` (with distance) |
| OS mock-location flag | must be false | `LOCATION_MOCKED`* |
| Reported accuracy | > 0 and ≤ 100 m | `LOCATION_ACCURACY_INVALID`* / `LOCATION_ACCURACY_TOO_LOW` |
| Fix age | ≤ 60 s old, ≤ 10 s in the future | `LOCATION_STALE` / `LOCATION_TIMESTAMP_IN_FUTURE`* |
| Travel since the previous accepted fix | ≤ 250 km/h (ignored below 1 km) | `LOCATION_IMPOSSIBLE_TRAVEL`* |

\* suspicious: written to the audit log as `geo.suspicious_location`. The same checks apply to the scanning device.

## Limits

* **Daily:** COMPLETED redemptions with the same branch-local `redemption_date`.
* **Monthly:** the subscription month containing now, `[starts_at + k months, starts_at + k+1 months)`. Every subscription month has the same allowance regardless of calendar month length.
* **Total:** all COMPLETED redemptions of the subscription.
* NULL limit = unlimited. Checked at generation, at scan and under a row lock at confirmation.

## Settlements

* `POST /admin/settlements/generate {periodStart, periodEnd, restaurantId?}` creates one `PENDING` settlement per restaurant and currency. It holds the COMPLETED, unsettled redemptions whose branch-local date falls in the period. Totals are sums of payout snapshots.
* `PENDING → APPROVED → PAID` (payment reference required). `PENDING`/`APPROVED → CANCELLED` releases its redemptions for a later settlement. `PAID` is final.
* A redemption in a non-cancelled settlement can't be cancelled.
* `GET /admin/reports/settlements?from&to[&restaurantId]` returns the payable total per restaurant and currency, split into unsettled, pending, approved and paid.

## Accounts and access

* Admin roles: `SUPER_ADMIN` (everything, incl. admins and roles), `ADMIN` (everything except admin accounts and roles), `RESTAURANT_MANAGER` (restaurants, branches, staff, menus; reads plans, redemptions, settlements, reports), `SUPPORT` (read-only). Custom roles can be created from the permission catalog. System roles' permissions are fixed. At least one active super admin always remains.
* Staff roles. Everything is limited to the staff member's restaurant and assigned branches; other branches look like 404.

  | Role | Permissions |
  | --- | --- |
  | `OWNER` / `MANAGER` | Redeem, read redemptions, statistics and payouts. Read-only staff directory: owners see the whole restaurant, managers see staff of their branches. Pause or resume lunch service at their branches (`branches:operate`; audited, branch colleagues notified in-app) |
  | `CASHIER` | Redeem and read redemptions |

  Staff can't change menus, prices, payouts, plan eligibility or staff accounts. Those are administrator tasks.
* Users only ever see their own profile, devices, subscriptions, payments, QR codes and redemptions.
* Suspending or disabling any account, pausing a restaurant, resetting a password or binding a new device takes effect on the very next request.

## Assumptions

* Lunch is redeemed in person by scanning the user's QR code at the branch. One menu = one lunch.
* A plan and all of its menus share one currency.
* Redemption counts and settlements use the branch's local date. `GET /subscriptions/me` reports `todayUtc` usage because a subscription isn't tied to one branch.
* GPS can be spoofed. The checks above raise the cost of fraud and leave an audit trail. They don't make spoofing impossible.
* Corporate invoicing (turning `INVOICE_PENDING` allocations into invoices and collecting them) is the next corporate-billing step. The data needed for it (billing account, reference and per-subscription company amount) is already recorded.
