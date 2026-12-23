# Architecture

## Overview

```mermaid
flowchart LR
  user[User app] --> web
  partner[Partner app] --> web
  admin[Admin dashboard] --> web
  web[nginx] --> api[Backend API]
  api --> pg[(PostgreSQL)]
  api --> redis[(Redis)]
```

One backend, one database. nginx serves the dashboard and forwards `/api`, `/health` and `/docs`, so the
dashboard and the API share an origin. PostgreSQL holds everything that matters. Redis holds rate-limit and
failed-login counters and may be emptied at any time.

## Backend: a modular monolith

```
src/
  main.ts, app.setup.ts     start-up, HTTP configuration
  bootstrap.ts              one-off job: permissions, roles, first administrator
  config/                   validated environment
  common/                   errors, response format, logging, guards, clock
  infrastructure/           Prisma and Redis clients
  health/
  modules/<name>/
    <name>.module.ts        controllers and wiring: HTTP only
    <name>.service.ts       use cases, transactions, audit
    <name>.dto.ts           validated input
    domain/                 pure rules without framework or database, where a module has any
```

| Area | Modules |
| --- | --- |
| Identity | `auth`, `admin-users`, `roles-permissions`, `users`, `audit-logs`, `notifications` |
| Corporate | `companies`, `company-employees` |
| Partners | `restaurants`, `restaurant-branches`, `restaurant-staff`, `lunch-menus`, `menu-items` |
| Sales | `subscription-plans`, `plan-menu-eligibility`, `promo-codes`, `payments`, `subscriptions` |
| Lunch | `qr-tokens`, `lunch-redemptions`, `restaurant-settlements` |
| Insight | `reports` |

### Boundaries

- A module writes only its own tables. To change something elsewhere it calls the exported service of the
  owner. The two exceptions are in `auth`: it creates users at registration, and withdraws QR codes when a
  device is unlinked. Settlements also stamp their id on redemptions.
- Modules may read other tables. `reports` does nothing else.
- Dependencies point one way: `lunch-redemptions` → `qr-tokens` → `subscriptions` → `payments`,
  `promo-codes`, `company-employees`. There are no cycles.
- A service that takes part in a larger change receives the open transaction (`Db`) as first argument.

### Request path

rate limit → authentication → authorisation → input validation → controller → service → response envelope

Every failure passes through one filter (`common/errors`), which decides the status and code and keeps
internals out of the response. Every log line of a request carries its id, which the client also receives as
`X-Request-Id` and in the body.

## Security

| Concern | Solution |
| --- | --- |
| Passwords | Argon2id. Unknown accounts cost the same time as known ones |
| Access token | JWT, 15 minutes. The session is checked on every request, so logout and suspension work at once |
| Refresh token | JWT signed with another key, single use. Reuse of an old one ends the session. A 30-second grace period returns the same successor, for lost responses and parallel tabs |
| Dashboard | Refresh token in an `HttpOnly`, `SameSite=Strict` cookie; access token in memory |
| Mobile | Refresh token in Keychain / Keystore; access token in memory |
| Administrators | Roles made of permissions. Nobody can hand out, or suspend, more than they have themselves |
| Restaurant staff | `CASHIER` or `MANAGER`, limited to a restaurant and usually a branch |
| Default deny | A route that declares neither `@Public()` nor `@AllowFor()` is refused |
| Device binding | One active device per user, see [business rules](../business-rules/README.md#devices) |
| QR codes | 256 random bits, 90 seconds, single use, stored as a hash, checked again at the counter |
| Rate limits | Per address in Redis, stricter for sign-in. Ten failed passwords lock an account for 15 minutes |
| Audit | Written in the transaction of the change. A database trigger rejects updates and deletes |
| Logs | JSON on stdout without headers, bodies or tokens |

## Decisions

| Decision | Reason |
| --- | --- |
| Prisma 7, not 8 | Prisma 8 came out in December 2026. It does not read `schema.prisma` and lacks some features of 7. Version 7 gets fixes until June 2028 |
| Node.js 24 | Jest needs 24.9 or later to load NestJS 12, whose packages are ES modules |
| CommonJS output | Supported by NestJS 12 and simpler with Jest and Prisma |
| TypeScript 6 in the backend | The NestJS tooling and ts-jest do not accept 7 yet. The dashboard uses 7 |
| Ant Design | Complete tables and forms, which is most of this dashboard |
| Independent npm projects | Each application installs, builds and deploys alone |
| Core code copied in both apps | `lib/core` is nearly the same in both. Two small copies are simpler than a shared package at this size. Extract one when they start to change together |
| Maps through a `MapLauncher` interface | Opens the phone's map app, so no API key is needed. An embedded map is another implementation |
| Integers for money | No rounding surprises. See [database](../database/README.md) |

## Where to extend

- **Online payments:** add a `PaymentMethod` and a pending state, a provider adapter in `payments`, and
  activate the subscription from the provider's verified webhook.
- **Corporate invoicing:** a new module that collects `payment_allocations` with `AWAITING_INVOICE` into
  invoices and marks them paid. Payments and subscriptions do not change.
- **Push or e-mail:** deliver the rows of `notifications` from a worker.
