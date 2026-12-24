# Backend API

NestJS 12 modular monolith on PostgreSQL 17 (Prisma 7) and Redis 7. It serves the admin dashboard, the
user app and the partner app: 146 operations under `/api/v1`, documented at `/docs`.

* Architecture and module map: [`docs/architecture`](../../docs/architecture/README.md)
* API conventions, flows and error codes: [`docs/api`](../../docs/api/README.md) · [endpoint list](../../docs/api/endpoints.md)
* Schema, constraints and concurrency guarantees: [`docs/database`](../../docs/database/README.md)
* Business rules (QR, geofence, limits, payments, settlements): [`docs/business-rules`](../../docs/business-rules/README.md)

## Run locally

```bash
# repo root: create .env (shared with docker compose) and start the dependencies
scripts/setup-env.sh
docker compose up -d postgres redis

cd apps/backend
npm ci && npm rebuild @prisma/engines   # npm 11 blocks install scripts by default; Prisma needs its engines
npm run db:migrate:deploy                # apply migrations
npm run db:seed                          # permissions, roles, first super admin (+ demo data if SEED_DEMO_DATA=true)
npm run start:dev                        # http://localhost:3000 · Swagger: /docs
```

The app reads `apps/backend/.env` first, then the repo root `.env`.

### Demo data

With `SEED_DEMO_DATA=true` and `SEED_DEMO_PASSWORD` set, the seed creates:

* 2 restaurants with 3 branches in Istanbul.
* Menus served Mon–Fri 11:30–15:00 local time.
* Plans `Basic Monthly` (standard menus) and `Premium Quarterly` (adds the premium menu).
* Promo code `WELCOME10`.
* Verified company `Acme` (50/50 split, billing account).
* Staff `cashier@greenfork.example` and `manager@harborgrill.example`.
* User `user@example.com`.

All demo accounts use `SEED_DEMO_PASSWORD`.

### Completing a payment locally

`PAYMENT_PROVIDER=sandbox` creates no real charge. Complete a pending payment in one of two ways:

* With `NODE_ENV` ≠ production, as the user: `POST /api/v1/payments/:paymentId/sandbox/complete {"outcome":"succeeded"}`.
* Or send the webhook yourself: `POST /api/v1/payments/webhooks/sandbox` with header `X-Sandbox-Signature: t=<unix>,v1=<hex HMAC-SHA256 of "<t>.<raw body>" with PAYMENT_SANDBOX_WEBHOOK_SECRET>` and body `{"id":"evt_…","type":"payment.succeeded","data":{"providerReference":"sbx_…","amount":"179.10","currency":"USD"}}`.

### Upgrading a database created by the foundation release

The foundation's two migrations were replaced by a new baseline, since nothing ran in production. Point `DATABASE_URL` / `POSTGRES_DB` at a new database (or drop and recreate the old one yourself), then run `npm run db:migrate:deploy && npm run db:seed`.

## Scripts

| Script | Purpose |
| --- | --- |
| `start:dev` / `start:prod` | Watch mode / run the compiled build (`dist/main.js`) |
| `build` | `prisma generate` + `nest build` (Swagger CLI plugin documents DTOs) |
| `lint`, `typecheck`, `format` | oxlint (type-aware), `tsc --noEmit`, prettier |
| `test` | Unit tests (Vitest, `src/**/*.spec.ts`) |
| `test:e2e` | Integration tests against real PostgreSQL + Redis (`test/*.e2e-spec.ts`) |
| `db:migrate:dev` / `db:migrate:deploy` | Create a migration (development) / apply migrations (CI, release) |
| `db:seed` | Build and run the idempotent seed |
| `db:studio` | Prisma Studio |

## Layout

```
src/
  bootstrap/          HTTP pipeline (prefix, helmet, CORS, ValidationPipe, Swagger), logger
  config/             zod-validated environment → AppConfigService
  common/             clock, pagination, money, local time, geo, validators, errors, filter, interceptor, middleware
  domain/             business policies (periods, eligibility, availability, limits, geofence, promo, allocation, settlement)
  infrastructure/     PrismaService, RedisService, Redis rate-limit storage
  modules/            22 feature modules (see docs/architecture)
  database/seed.ts    idempotent seed
prisma/               schema.prisma, migrations/
test/                 integration suites + support (global setup, test app, fixtures)
```

## Tests

```bash
npm test            # 76 unit tests
npm run test:e2e    # 83 integration tests (needs: docker compose up -d postgres redis)
```

* **Unit tests** cover:
  * calendar-month periods and subscription-month windows;
  * branch-local availability;
  * the 200 m geofence boundary and the anti-spoofing checks;
  * daily, monthly and total limits;
  * promo rules and rounding;
  * B2B allocation and settlement totals;
  * the QR codec, password hashing, guards, the error filter, config and rate-limit storage.
* **Integration tests** boot the full `AppModule` over HTTP against an isolated `<database>_test` database. The test setup creates, migrates and truncates it, so it never touches development data. Tests replace the clock (expiry), the password-hash cost and the notification transport (to read codes). They cover:
  * registration (B2C/B2B), authentication, password reset, verification, device binding and RBAC;
  * restaurant, branch and menu CRUD, plan creation and menu assignment, discovery;
  * purchase, webhooks, idempotency, promo validation and concurrent overuse, B2B allocation, expiry;
  * QR 30-second expiry, replay, simultaneous scans and confirmations, the 200 m geofence, wrong-branch and unauthorized-staff scans, lower-tier plans;
  * daily, monthly and total limits, payout snapshots, settlement generation and workflow, reports;
  * security and fraud acceptance (IDOR, ADMIN vs SUPER_ADMIN, QR rollback and Redis/PostgreSQL consistency, geofence edge cases, B2B allocation, input hardening);
  * user and partner app support: discovery rows, history filters, upgrade plans, pending purchase cancellation, scan log and activity, suspicious scans, idempotent confirmation, the partner staff directory and the branch lunch switch.

Tests use **Vitest** (Jest-compatible API). NestJS 12 is ESM-only and Jest can't run it reliably (see the architecture decision log).
