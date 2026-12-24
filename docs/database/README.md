# Database design

PostgreSQL 17. Source of truth: `apps/backend/prisma/schema.prisma`. Migrations live in `apps/backend/prisma/migrations`:

| Migration | Purpose |
| --- | --- |
| `*_init` | All tables, enums, indexes and foreign keys |
| `*_integrity_rules` | `CHECK` constraints, the one-active-device partial unique index, and the immutability triggers on `lunch_redemptions` and `audit_logs` |

> The foundation release had two earlier migrations. Nothing ran in production, so they were replaced by this baseline when the full domain model landed. Development databases created from the foundation should be recreated (see the backend README).

## Conventions

* UUID primary keys. `snake_case` tables and columns.
* `timestamptz(3)` for instants (UTC). `date` for branch-local calendar dates (redemption date, settlement period). `"HH:mm"` strings for local times.
* Money is `DECIMAL(12,2)` (settlement totals `DECIMAL(14,2)`) next to `currency CHAR(3)`. The format is enforced by `CHECK`.
* **Snapshots:** anything that drives money is copied at the moment it's used. Subscriptions snapshot plan name, duration, limits, price, discount and the split. Redemptions snapshot payout, regular price, currency and menu name. Editing a plan or menu never changes history or settlements.
* **Soft delete** (`deleted_at`) for everything referenced by financial history: admins, restaurants, branches, staff, menus, plans, promo codes, companies. Join and child tables use `ON DELETE CASCADE`. Financial references use `RESTRICT`.

## Entities

```
admin_users ─< admin_user_roles >─ roles ─< role_permissions >─ permissions
refresh_tokens · password_reset_tokens · audit_logs (append-only) · notifications

companies ─1 corporate_billing_accounts
    │  └─< company_employees (invitation) ─1 users ─< user_devices (≤1 active)
    │                                         │  └─< verification_codes
    └─< payment_allocations >─ user_subscriptions >─ subscription_plans ─< subscription_plan_menus >─ lunch_menus ─< menu_items
                 │                  │   │                     └─< promo_code_plans >─ promo_codes ─< promo_code_usages
                 └── payments ──────┘   │
                     payment_webhook_events
restaurants ─< restaurant_branches ─< lunch_menus
     │               └─< restaurant_staff_branches >─ restaurant_staff
     └─< restaurant_settlements ─< lunch_redemptions >─ qr_tokens >─ user_devices
```

### Identity & access
| Table | Notes |
| --- | --- |
| `admin_users` | Unique email, Argon2id hash, status, soft delete |
| `roles`, `permissions`, `role_permissions`, `admin_user_roles` | RBAC. System roles (`is_system`) are managed by the seed |
| `refresh_tokens` | All principal types. SHA-256 hash, `family_id` (session), `rotated_at`/`revoked_at` for reuse detection, `device_id` (bound device) |
| `password_reset_tokens` | SHA-256 hash, single use, short-lived |
| `verification_codes` | Email/phone ownership codes (hash, attempts, destination) |

### Subscribers & companies (B2C / B2B)
| Table | Notes |
| --- | --- |
| `users` | Unique email and phone. `account_type` B2C/B2B. `company_id`, `company_employee_id` (unique). Verification timestamps |
| `user_devices` | **Partial unique index `(user_id) WHERE revoked_at IS NULL`**: at most one active device per user. `secret_hash` = SHA-256 of the server-issued device secret |
| `companies` | Unique `tax_id`. Status (`PENDING_VERIFICATION` → `ACTIVE`). `default_allocation_type` |
| `corporate_billing_accounts` | One per company. Unique `billing_reference`, billing email, payment terms |
| `company_employees` | Invitation per `(company_id, invited_email)`: hashed single-use code with expiry, status `INVITED`/`ACTIVE`/`REMOVED`, optional allocation override |

### Restaurants & menus
| Table | Notes |
| --- | --- |
| `restaurants` | Name, description, logo, contact (email, phone, website), status |
| `restaurant_branches` | Exactly one restaurant. Address, `latitude`/`longitude` (range-checked), IANA `timezone`, `opening_hours` (JSON array of `{day, open, close}`), `is_lunch_available`, lunch window (`lunch_start_time < lunch_end_time`) |
| `restaurant_staff` + `restaurant_staff_branches` | Staff belong to one restaurant and operate only their assigned branches |
| `lunch_menus` | Per branch. `regular_price`, **`restaurant_payout_amount`**, `currency`, `available_days` (ISO weekdays, checked ⊆ 1..7), `start_time < end_time`, `valid_from ≤ valid_until`, status |
| `menu_items` | Name, description, image, `display_order` |

### Plans, subscriptions, promotions
| Table | Notes |
| --- | --- |
| `subscription_plans` | `price`, `currency`, `duration_months ≥ 1`, nullable `total/daily/monthly_lunch_limit` (NULL = unlimited), `is_active` |
| `subscription_plan_menus` | Exactly the menus a plan allows. Unique `(plan, menu)` |
| `user_subscriptions` | Snapshots + allocation. **CHECKs:** `total_price = list_price − discount_amount`, `user_contribution + company_contribution = total_price`, company required unless `USER_PAYS_100`, `ACTIVE` ⇒ period set |
| `promo_codes` | Percentage (≤ 100) or fixed (currency required), validity window, `min_purchase_amount`, `max_total_usage`, `per_user_limit`, `usage_count ≤ max_total_usage` (CHECK), `is_active` |
| `promo_code_plans` | Applicable plans (none = all) |
| `promo_code_usages` | One per subscription. `RESERVED` → `CONFIRMED` / `RELEASED` |

### Payments
| Table | Notes |
| --- | --- |
| `payments` | One provider charge. Unique `idempotency_key` and `(provider, provider_reference)`. `refunded_amount ≤ amount` (CHECK). Status incl. partial/full refund |
| `payment_allocations` | Who owes what: USER lines (settled by a payment) and COMPANY lines (`INVOICE_PENDING` against the billing account, with its billing reference) |
| `payment_webhook_events` | Unique `(provider, event_id)`: each verified event is processed exactly once |

### QR & redemption
| Table | Notes |
| --- | --- |
| `qr_tokens` | Durable record of every issued code: user, subscription, branch, menu, device, `nonce_hash` (unique), issue/expiry, reported location, accuracy and measured distance, scan and redeem times. Live state is in Redis |
| `lunch_redemptions` | **Immutable.** Unique `qr_token_id` and `transaction_reference`. user, subscription, restaurant, branch, menu, staff, `redemption_date` (branch-local), `redeemed_at`, `restaurant_payout_amount_snapshot`, `regular_price_snapshot`, currency, menu name, status (`COMPLETED`/`CANCELLED`), `settlement_id`. A trigger forbids `DELETE`, changes to any snapshot or identity column, and reinstating a cancelled row |
| `qr_scan_attempts` | **Append-only** (trigger). Every partner scan and confirmation attempt: restaurant, branch, staff, token (when the payload was genuinely signed), outcome (`VERIFIED`, `REJECTED`, `CONFIRMED`, `CONFIRM_REJECTED`), error code (required for rejections, by `CHECK`), branch-local date. Feeds the partner dashboard and fraud review |
| `restaurant_settlements` | Per restaurant, period and currency. Count and total from snapshots. `PENDING` → `APPROVED` → `PAID` / `CANCELLED` with approver, payment reference and timestamps |

### Cross-cutting
| Table | Notes |
| --- | --- |
| `notifications` | Recipient, channel, template, **redacted** body (codes and tokens are never stored), delivery status |
| `audit_logs` | Append-only (trigger). Actor, action, entity, before/after, metadata, IP, user agent, request id |

## Redis keys

| Key | Value | TTL |
| --- | --- | --- |
| `qr:token:<id>` | Live QR state (`ISSUED` → `SCANNED` → `REDEEMING` → `REDEEMED`/`FAILED`, or `REVOKED`) | 30 s validity + 60 s confirmation window + 10 min retention |
| `qr:verification:<id>` | token id | `QR_VERIFICATION_TTL_SECONDS` |
| `qr:user:<userId>` | the user's newest token (generating a new one revokes it) | as the token |
| `geo:last:<type>:<id>` | last accepted location fix (impossible-travel check) | 6 h |
| `throttle:*` | rate-limit counters | window |
| `jobs:subscription-maintenance` | single-instance job lock | 55 s |

## Concurrency guarantees

| Operation | Mechanism |
| --- | --- |
| Purchase (one at a time per user) | `pg_advisory_xact_lock(hash(user))` |
| Promo code overuse | `SELECT … FOR UPDATE` on the promo row for the whole purchase transaction, then `usage_count` checked and incremented. `CHECK usage_count ≤ max_total_usage` as backstop |
| Webhook replay | `INSERT … ON CONFLICT DO NOTHING` on `(provider, event_id)`. Payment status changes are conditional (`WHERE status = 'PENDING'`) |
| Subscription activation | Row lock on the subscription. Activation only from `PENDING_PAYMENT` |
| QR scan / confirm | Atomic Redis Lua compare-and-set (exactly one scan and one confirmation succeed). A repeated confirmation with the same verification by the same staff member returns the original redemption (idempotent) |
| QR state vs. database | Redis holds the live state; PostgreSQL holds the record. After a redemption both say `REDEEMED`. If the transaction fails, the token becomes `REVOKED` in PostgreSQL and `FAILED` in Redis, and nothing is written to `lunch_redemptions`. When the Redis key has expired, scans fall back to the database (`QR_ALREADY_USED` / `QR_EXPIRED`); a code is never accepted on the database record alone. Covered by `test/security-and-fraud.e2e-spec.ts` |
| Redemption | Row lock on the subscription (limits re-counted under the lock), conditional token update (`ISSUED`/`SCANNED` → `REDEEMED`), unique `qr_token_id` |
| Settlement generation | `UPDATE lunch_redemptions SET settlement_id = … WHERE settlement_id IS NULL …`: each redemption is claimed by one settlement only |
| One active device | Partial unique index |

## Indexes

Indexes follow the queries the API runs. Every foreign key used for filtering has a leading index:

* **User id:** subscriptions, redemptions, QR tokens, devices and payments (through the subscription).
* **Restaurant / branch id:** branches, staff, redemptions, settlements, scan attempts.
* **Menu id:** plan menus, redemptions.
* **Status:** subscriptions (`user_id, status`, `plan_id, status`, `status, ends_at`), payments, settlements, QR tokens.
* **Lookups:** redemption dates, payment provider references (unique `provider, provider_reference`), QR token identifiers (primary key + unique `nonce_hash`).

Added by `20261224130000_performance_indexes`:

| Index | Serves |
| --- | --- |
| `lunch_redemptions (branch_id, redemption_date)` | Partner history and statistics by branch and date |
| `lunch_redemptions (lunch_menu_id, redemption_date)` | Menu filter, most popular menus |
| `lunch_redemptions (restaurant_id, currency, redemption_date) WHERE status = 'COMPLETED' AND settlement_id IS NULL` | Settlement generation. The partial index only holds unsettled redemptions, so its size tracks open payables, not total history. `EXPLAIN` uses it for the claim query |
| `qr_tokens (branch_id, status, scanned_at)` | Codes waiting for confirmation (partner dashboard) |
| `user_subscriptions (plan_id, status)` | Admin filters and plan statistics |

All list endpoints paginate with `LIMIT/OFFSET` on indexed sort keys, capped at 100 rows per page. For very deep pages in the audit log or redemptions, keyset pagination on `(created_at, id)` / `(redeemed_at, id)` is the upgrade path. `prisma migrate diff` against a migrated database reports no drift; the partial indexes are created in SQL migrations.

## Operations

* Apply migrations as a release step: `docker compose run --rm migrate` or `npm run db:migrate:deploy`.
* The seed is idempotent. It syncs permissions and system roles, creates the first super admin only when none exists, and creates demo data only when `SEED_DEMO_DATA=true` and it's not already present.
* Integration tests use a separate `<database>_test` database that they create, migrate and truncate themselves.
