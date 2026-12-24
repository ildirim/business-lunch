# Architecture

## 1. System overview

```
                 ┌───────────────────┐      ┌────────────────────┐
  Subscribers ── │  User app         │      │  Partner app       │ ── Restaurant staff
                 │  Flutter          │      │  Flutter           │
                 └─────────┬─────────┘      └─────────┬──────────┘
                           │ HTTPS (JSON, Bearer JWT, X-Device-Id)
  Platform staff           ▼                          ▼
  ┌─────────────┐   ┌──────────────────────────────────────────────┐
  │ Admin SPA   │──▶│ Gateway (Nginx) :8080                         │
  │ React + AntD│   │  /          → admin (static SPA)              │
  └─────────────┘   │  /api, /docs, /health → backend               │
                    └───────────────────────┬──────────────────────┘
                                            ▼
                    ┌──────────────────────────────────────────────┐
                    │ Backend API — NestJS modular monolith         │
                    └───────────┬───────────────────────┬──────────┘
                                ▼                       ▼
                         PostgreSQL 17            Redis 7
                     (system of record)   (rate limits; later: caches, locks, queues)
```

The MVP is a **modular monolith**: one deployable backend, internally split into modules with
explicit boundaries. It avoids distributed transactions (redemption, payment and settlement
must be atomic) while keeping modules separable later.

## 2. Repository layout

| Path | Contents |
| --- | --- |
| `apps/backend` | NestJS API, Prisma schema + migrations, seed |
| `apps/admin` | React admin dashboard (Vite, Ant Design) |
| `apps/user-app` | Flutter subscriber app |
| `apps/partner-app` | Flutter restaurant staff app |
| `infrastructure/nginx` | Gateway configuration |
| `infrastructure/docker` | Container notes (Dockerfiles live next to each app) |
| `docs/` | Architecture, API (+ client integration), database, business rules, security, testing, deployment |
| `scripts/` | `setup-env.sh` (creates `.env` with secrets), `verify.sh` (all builds/tests), `live-acceptance.sh` (cross-app scenarios), `security-smoke.sh`, `audit-api-paths.py` |

## 3. Backend structure

```
src/
  main.ts                    process bootstrap (logger, keep-alive, listen)
  app.module.ts              composition root
  bootstrap/                 HTTP pipeline (prefix, helmet, CORS, validation, Swagger) + logger
  config/                    zod-validated environment → typed AppConfigService
  common/                    cross-cutting: decorators, errors, filters, interceptors, middleware
  infrastructure/            technical adapters: database (Prisma), redis, rate-limit
  modules/<domain>/          one folder per business capability
  database/seed.ts           idempotent permission/role/admin seed
  generated/prisma/          Prisma client (generated, not committed)
```

### Module rules

1. A module owns its tables. Other modules call its **exported service**, never its tables.
2. Controllers do HTTP only (DTO validation, status codes, Swagger); services hold rules.
3. Cross-module writes that must be atomic use `PrismaService.runInTransaction()` and pass
   the transaction client down (e.g. `AuditLogService.record(entry, tx)`).
4. Errors are thrown as `AppError` with a stable `code`; the global filter maps them.
5. No module reads `process.env`; configuration comes from `AppConfigService`.

### Modules

| Module | Responsibility | Main routes |
| --- | --- | --- |
| `AuthModule` (+ global `AuthCoreModule`) | Admin, user and partner sign-in, refresh rotation, logout, forgot/reset password, email/phone verification; hashing, tokens, guards | `/auth/*`, `/auth/admin/*`, `/partner/auth/*`, `/partner/me` |
| `AdminModule` | Administrator accounts | `/admin/users` |
| `RolesModule` | Roles and the permission catalog | `/admin/roles`, `/admin/permissions` |
| `UsersModule` | Profiles, one-active-device binding, invitation acceptance, admin user management | `/users/me*`, `/admin/app-users` |
| `CompaniesModule` | Companies, verification, corporate billing accounts | `/admin/companies*` |
| `CompanyEmployeesModule` | Invitations, membership, funding resolution | `/admin/companies/:id/employees`, `/admin/company-employees/*` |
| `RestaurantsModule` | Restaurants (admin) and subscriber discovery (geo SQL) | `/admin/restaurants*`, `/restaurants*` |
| `RestaurantBranchesModule` | Branches (admin), subscriber branch view, partner branch scope | `/admin/.../branches`, `/branches/:id`, `/partner/branches*` |
| `RestaurantStaffModule` | Staff accounts and branch assignments; read-only partner directory | `/admin/branches/:id/staff`, `/admin/staff/*`, `/partner/staff*` |
| `LunchMenusModule` | Menus (admin) and subscriber menu views with eligibility/availability | `/admin/.../menus`, `/menus/:id`, `/branches/:id/menus` |
| `MenuItemsModule` | Menu items | `/admin/menus/:id/items`, `/admin/menu-items/*` |
| `SubscriptionPlansModule` | Plans and plan→menu eligibility; purchasable catalogue | `/admin/subscription-plans*`, `/subscriptions/plans*` |
| `SubscriptionsModule` (+ `SubscriptionLifecycleModule`) | Purchase, activation/cancellation, history, maintenance job | `/subscriptions/*`, `/admin/subscriptions*` |
| `PromoCodesModule` | Promo codes, usages, locked reservation | `/admin/promo-codes*` |
| `PaymentsModule` | Provider abstraction (sandbox provider), webhooks, payment records | `/payments/*`, `/admin/payments*` |
| `QrModule` | Dynamic QR generation, scan, confirm (idempotent replay), status (Redis state machine), scan log and activity | `/qr/*`, `/partner/qr/*` |
| `LunchRedemptionsModule` | Atomic redemption, user/partner/admin history, statistics, cancellation | `/users/me/redemptions`, `/partner/redemptions*`, `/partner/statistics`, `/admin/redemptions*` |
| `RestaurantSettlementsModule` | Settlement generation and workflow | `/admin/settlements*` |
| `NotificationsModule` | Templated notifications, delivery adapter, inbox | `/notifications/*`, `/admin/notifications` |
| `AuditLogModule` | Append-only audit trail and its API | `/admin/audit-logs*` |
| `ReportsModule` | Read-only KPI and payable reports | `/admin/reports/*` |
| `HealthModule` | Liveness/readiness | `/health/*` |

### Domain layer (`src/domain`)

Reusable business policies, free of HTTP concerns. Pure functions are unit-tested in `domain.spec.ts`;
`DomainModule` (global) exposes the database-backed services.

| Policy | Code |
| --- | --- |
| Subscription period & calendar months | `subscription-period.ts` |
| Subscription eligibility | `services/subscription-eligibility.service.ts` |
| Menu–plan eligibility | `services/menu-plan-eligibility.service.ts` |
| Menu availability (branch time zone) | `menu-availability.ts` |
| Lunch limits | `redemption-limits.ts`, `services/redemption-limits.service.ts` |
| Geofence & anti-spoofing | `geolocation.ts`, `services/geolocation.service.ts` |
| Promo validation & discount | `promo-discount.ts` |
| Payment allocation (B2C/B2B) | `payment-allocation.ts` |
| Payout snapshot & settlement totals | `settlement.ts` |

`Clock` (`src/common/clock`) is injected wherever "now" matters, so expiry rules are deterministic in tests.

## 4. Request pipeline

```
RequestContextMiddleware   request id (adopts valid X-Request-Id), access log on finish
→ JwtAuthGuard             @Public() or Bearer JWT → session still active → load principal
→ PrincipalThrottlerGuard  Redis-backed limits per principal (IP when anonymous);
                           stricter per-IP "auth" bucket on @SensitiveRateLimit() routes
→ PermissionsGuard         @AllowPrincipals(...) and @RequirePermissions(...)
→ ValidationPipe           class-validator DTOs, whitelist + forbidNonWhitelisted
→ Controller → Service
→ ResponseEnvelopeInterceptor  { success: true, data, requestId, timestamp }
→ AllExceptionsFilter          { success: false, error: { code, message, details? }, ... }
```

The guard order is fixed by registering all three in `SecurityModule`.

## 5. Security model

| Concern | Implementation |
| --- | --- |
| Passwords | Argon2id (19 MiB, t=2, p=1; `@node-rs/argon2`), dummy-hash verification for unknown accounts, transparent rehash (incl. upgrade of foundation-era scrypt hashes), policy ≥ 10 chars with letters and digits |
| Access tokens | HS256 JWT, 15 min, `iss`/`aud` checked, claims `sub`, `typ` (ADMIN/USER/RESTAURANT_STAFF), `sid` (session) |
| Refresh tokens | 48 random bytes, stored as SHA-256, rotated on every use; reuse of a spent token revokes the whole session (family) |
| Revocation | Every request checks that the session still has a live refresh token, so sign-out and theft detection end access tokens immediately |
| Fresh authorization | Principal status and permissions are loaded from the database on every request; suspensions apply at once |
| RBAC | Admins: roles → permissions (DB). Restaurant staff: fixed permission set per `StaffRole` (OWNER/MANAGER/CASHIER), scoped to restaurant/branch |
| Device binding | One active device per user (partial unique index). Binding requires the password, revokes the previous device and all other sessions, and issues a device secret (stored hashed). QR generation needs the bound session + `X-Device-Id` + `X-Device-Secret` |
| QR codes | `BLQR.<payload>.<HMAC-SHA256>`, 30 s validity, bound to user/subscription/branch/menu/device. Redis Lua state machine (one scan, one confirmation), DB row lock + conditional update + unique `qr_token_id`. Geofence on both phones |
| Payments | Provider port (`PaymentProvider`); webhook signature verification over the raw body; idempotent event processing; activation only from verified events |
| Staff scope | Every partner query is filtered by the staff member's restaurant and assigned branches; out-of-scope ids answer 404 |
| Rate limiting | Redis Lua fixed-window counter shared by all instances; gateway adds a per-IP `limit_req` |
| Transport/headers | helmet, CORS allow-list, 1 MB body limit, `trust proxy` behind the gateway |
| Audit | Append-only `audit_logs` (DB trigger blocks UPDATE/DELETE); sign-ins, failures and sign-outs recorded with IP, user agent, request id |
| Secrets | Only from environment; validated (≥ 32 chars) at startup; `.env` is git-ignored; `scripts/setup-env.sh` generates them |

## 6. Observability

* JSON logs on stdout in containers (`LOG_FORMAT=json`), readable output locally.
* One access-log line per request with request id, status, duration, principal.
* Unhandled errors logged with stack and request id; clients receive a generic 500.
* `GET /health/live` (liveness, no dependencies) and `GET /health/ready` (PostgreSQL + Redis,
  503 when either fails; answers 503 during graceful shutdown).

## 7. Key decisions

| Decision | Reason |
| --- | --- |
| Modular monolith | Atomic money/redemption flows; small team; modules can be split later |
| Prisma 7 (`prisma-client` generator + `@prisma/adapter-pg`) | Typed queries, migrations; v8 was days old at bootstrap time, so 7.10 is pinned |
| NestJS 12, ESM | Current major. Nest 12 packages are ESM-only |
| **Vitest instead of Jest** (backend) | The brief asks for Jest, but Nest 12 is ESM-only and ships with Vitest. Jest's ESM support is still experimental and does not run Nest 12 reliably. Vitest has a Jest-compatible API (`describe`/`it`/`expect`, `vi.fn()` instead of `jest.fn()`) |
| Own JWT guard (not Passport) | Small, explicit, testable; principal loading and session checks in one place |
| Redis for live QR state, PostgreSQL for the record | Sub-second atomic transitions and TTLs in Redis; durable, auditable rows in PostgreSQL |
| Sandbox payment provider | No gateway was specified; the sandbox implements the real contract (signed webhooks) so a production provider is a new `PaymentProvider` class |
| Argon2id via `@node-rs/argon2` | The brief requires Argon2 or bcrypt; napi-rs ships prebuilt binaries (incl. Alpine/musl), so no compiler in images |
| Redis-backed throttling | Limits hold across API instances |
| Ant Design for the admin | Required by the dashboard brief; complete data-heavy component set (tables, forms, drawers) with one design system |
| Admin refresh token in an httpOnly cookie | `session: "cookie"` mode: SameSite=Strict, scoped to /auth/admin, invisible to JavaScript; the access token stays in memory |
| User app: server-issued QR only, capped auto-refresh | The QR shows only the API's opaque signed token. An expired code is replaced automatically at most twice, then the user must ask again, so an unattended screen cannot mint tokens indefinitely. Location is checked on the phone for fast feedback, and the API re-checks it |
| Separate Flutter apps, duplicated `core/` | Each app builds independently as specified; extract a shared Dart package once the API surface stabilises |
| Money as `DECIMAL(12,2)` + currency | No float rounding; multi-currency ready |
