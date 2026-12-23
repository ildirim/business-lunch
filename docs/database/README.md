# Database

PostgreSQL 18. The model is [`schema.prisma`](../../apps/backend/prisma/schema.prisma); the rules Prisma
cannot express are at the end of the
[first migration](../../apps/backend/prisma/migrations).

```mermaid
erDiagram
  RESTAURANT ||--o{ BRANCH : has
  RESTAURANT ||--o{ STAFF : employs
  BRANCH |o--o{ STAFF : "works at"
  BRANCH ||--o{ LUNCH_MENU : serves
  LUNCH_MENU ||--o{ MENU_ITEM : contains
  PLAN ||--o{ PLAN_MENU_ELIGIBILITY : includes
  LUNCH_MENU ||--o{ PLAN_MENU_ELIGIBILITY : "included in"
  USER ||--o{ USER_DEVICE : uses
  USER ||--o{ SUBSCRIPTION : buys
  PLAN ||--o{ SUBSCRIPTION : "sold as"
  PROMO_CODE |o--o{ SUBSCRIPTION : discounts
  SUBSCRIPTION ||--|| PAYMENT : "paid by"
  PAYMENT ||--|{ PAYMENT_ALLOCATION : "split into"
  COMPANY |o--o{ PAYMENT_ALLOCATION : owes
  COMPANY ||--o{ COMPANY_EMPLOYEE : has
  USER ||--o| COMPANY_EMPLOYEE : "is"
  SUBSCRIPTION ||--o{ QR_TOKEN : for
  QR_TOKEN ||--o| REDEMPTION : becomes
  SETTLEMENT |o--o{ REDEMPTION : pays
```

Not shown: `admin_users`, `roles`, `permissions` and their link tables, `auth_sessions`, `notifications`,
`audit_logs`.

## Conventions

- **Ids** are UUID v7: hard to guess and still ordered by time, which keeps indexes compact.
- **Money** is an integer in minor units next to an ISO 4217 currency. One amount can be at most
  about 21 million in a two-decimal currency.
- **Times** are `timestamptz`. `businessDate` and settlement periods are calendar days in `BUSINESS_TIMEZONE`.
- **Copies of terms.** A subscription copies the plan's limits, a payment its price, and a redemption the
  menu's payout. Later edits do not change what was sold or served. Which menus a plan includes is read
  live.
- **Records are switched off, not deleted.** Foreign keys refuse to delete anything with history.

## Rules kept by the database

| Rule | How |
| --- | --- |
| One active subscription per user | Partial unique index |
| One active device per user | Partial unique index |
| One redemption per QR code, one payment per subscription | Unique columns |
| A session belongs to exactly one account | Check |
| A cashier has a branch | Check |
| Company share matches the funding type | Check |
| Amount = list price − discount | Check |
| Promo code not used too often | Check, and a conditional update |
| Audit log cannot be changed | Trigger |

That allocations add up to the payment is guaranteed by the code that splits it, not by the database.

## Locks

| Operation | Locks | Prevents |
| --- | --- | --- |
| Redeem | QR token, then subscription | Two lunches for one code; two codes passing the daily limit |
| Activate subscription, change device | User | Two active subscriptions or devices |
| Create settlement | Restaurant | Paying one lunch twice |

## Migrations

```bash
cd apps/backend
npm run db:migrate:dev -- --name what_changes   # development: creates and applies
npm run db:migrate                              # production: applies only
```

Compose runs the second one before the API starts. Never edit a migration that has been applied.
`audit_logs` and `qr_tokens` grow without limit; plan an archive before they become large.
