# Business rules

Model A: users buy plans, and the platform pays restaurants a fixed amount per lunch served.

| # | Rule | Where |
| --- | --- | --- |
| 1 | A restaurant has several branches | `restaurant_branches` |
| 2 | A branch has its own address and coordinates | Same, range-checked |
| 3 | A branch has several lunch menus | `lunch_menus` |
| 4 | A menu has several items | `menu_items` |
| 5 | A menu has the payout amount for the restaurant | `lunch_menus.payoutMinor` |
| 6 | A plan includes several menus | `plan_menu_eligibility` |
| 7 | A plan lasts a number of months | `subscription_plans.durationMonths` |
| 8 | Users redeem only menus of their active plan | [`entitlement.ts`](../../apps/backend/src/modules/subscriptions/domain/entitlement.ts) |
| 9 | Higher-priced menus need a higher plan, unless assigned deliberately | Tiers, below |
| 10 | B2C users pay 100% | [`allocation.ts`](../../apps/backend/src/modules/payments/domain/allocation.ts) |
| 11 | B2B: company, employee or both pay | Same |
| 12 | Corporate billing can be added | `payment_allocations` |
| 13 | Every redemption is traceable | `redemptions`, `audit_logs` |

## May this user have this lunch now?

Checked when the code is created **and** when it is scanned. The first rule that fails gives the answer:

1. The subscription is active and not over: `NO_ACTIVE_SUBSCRIPTION`
2. The menu is assigned to the plan: `MENU_NOT_IN_PLAN`
3. The plan's tier is high enough, or the menu was assigned with an override: `MENU_TIER_TOO_HIGH`
4. Menu, branch and restaurant are active: `MENU_UNAVAILABLE`
5. Today and now are within serving hours: `MENU_NOT_SERVED_NOW`
6. The subscription has lunches left in total: `TOTAL_LIMIT_REACHED`
7. The subscription has lunches left today: `DAILY_LIMIT_REACHED`

At the counter the code itself must also be known, unused, not replaced and not expired, the user and
device active, and the cashier's branch the right one.

## Tiers

A plan has a `tier`, a menu a `minTier`; higher means more expensive. Assigning a menu above the plan's
tier fails unless the administrator sets `tierOverride`, which is stored and audited. Raising a menu's
`minTier` later removes it from lower plans that have no override.

## Who pays

| Funding | User | Company |
| --- | --- | --- |
| `SELF`: every B2C user, and employees not yet approved | 100% | 0 |
| `COMPANY` | 0 | 100% |
| `SHARED` | the rest | share in basis points, rounded down |

The promo discount is taken off first. The user's part needs a receipt or bank reference before the plan
starts. The company's part is recorded as `AWAITING_INVOICE`, and the lunch works meanwhile: the platform
carries that risk.

## Companies

1. A company applies (`POST /companies/register`) and waits for approval.
2. After approval it gives its join code to employees, who enter it when they register.
3. An administrator approves each employee and sets who pays.

Changes apply to the next subscription, not the current one.

## Devices

An account works on one phone. Signing in on another one moves it there and signs the old phone out. That is
possible once per 24 hours. For a lost phone, support resets the device and the user can sign in at once.

## Payouts

A redemption stores the menu's payout at that moment. A settlement adds up the unsettled lunches of a
finished period for one restaurant, one settlement per currency, and is marked paid with the bank reference.
A lunch belongs to at most one settlement.

## Assumptions

The brief left these open. Each can be changed in the place named.

| Assumption | Change it in |
| --- | --- |
| One active subscription per user; no queued renewals | `subscriptions.service.ts` and a partial index |
| One lunch a day unless the plan says otherwise; the total cap is optional | Plan fields |
| A subscription starts at once and ends on the same day of a later month (31 January + 1 month = 28 or 29 February) | `addMonths` |
| One timezone for the whole platform; `.env.example` sets Asia/Baku | `BUSINESS_TIMEZONE` |
| No default currency: each plan and menu names its own | Data |
| The code is for one chosen menu, not for the restaurant in general | `qr-tokens` |
| Cashiers do not see payout amounts, managers do; users never do | `STAFF_PERMISSIONS`, services |
| A user belongs to one company at most | Unique column |
| Administrators, not the company itself, manage employees for now | `company-employees` |
