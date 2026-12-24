# Business Lunch Platform

Subscription platform that connects subscribers with partner restaurants. Users buy a lunch plan,
show a QR code at a partner branch, and the platform pays the restaurant a fixed amount per
redeemed lunch (Model A). Corporate (B2B) subscriptions are built into the data model.

| App | Stack | Path |
| --- | --- | --- |
| Backend API | NestJS 12, PostgreSQL 17, Prisma 7, Redis 7 | [`apps/backend`](apps/backend/README.md) |
| Admin dashboard | React 19, TypeScript, Vite 8, Ant Design 6, Recharts, TanStack Query, React Router 8 | [`apps/admin`](apps/admin/README.md) |
| User app | Flutter 3.50, Riverpod, Dio, GoRouter, Freezed, Google Maps, geolocator, az/en/ru | [`apps/user-app`](apps/user-app/README.md) |
| Partner app | Flutter 3.50, Riverpod, Dio, GoRouter, mobile_scanner | [`apps/partner-app`](apps/partner-app/README.md) |

Documentation: [architecture](docs/architecture/README.md) · [API](docs/api/README.md) ([endpoints](docs/api/endpoints.md), [client integration](docs/api/integration.md)) ·
[database](docs/database/README.md) · [business rules](docs/business-rules/README.md) · [security](docs/security/README.md) ·
[testing & QA](docs/testing/README.md) · [deployment](docs/deployment/README.md)

## What the backend does

* **Three audiences, three sign-in flows.** Admins, subscribers and restaurant staff each get JWT access tokens with rotating refresh tokens, logout, and forgot/reset password. Subscribers also get email/phone verification.
* **RBAC.** Admin roles: `SUPER_ADMIN`, `ADMIN`, `RESTAURANT_MANAGER`, `SUPPORT`, plus custom roles. Staff are scoped to their restaurant's assigned branches. Users only see their own data.
* **Catalogue.** Restaurants → branches (coordinates, time zone, opening hours, lunch window) → menus (per-branch price and restaurant payout, days, hours, validity) → items. Plans list exactly the menus they allow.
* **Discovery.** Radius search, distance sorting, name search, city/district or map area, plan-eligibility and "serving now" filters.
* **Subscriptions.** Purchase with server-side promo codes (no overuse under concurrency) and B2C/B2B allocation (`USER_PAYS_100`, `SPLIT_50_50`, `COMPANY_PAYS_100`). Activation only from verified payment webhooks. Calendar-month expiry.
* **Dynamic QR.** Codes are valid for 30 seconds, signed, single-use, and bound to user, subscription, branch, menu and device. A 200 m geofence applies to both phones, with anti-spoofing checks. Scan and confirm are two steps with atomic Redis transitions, followed by an immutable redemption with payout snapshots.
* **Settlements.** Generated from snapshots, each redemption settled at most once, with a PENDING → APPROVED → PAID workflow and date-range payable reports.
* **Audit log** (append-only), notifications, statistics and reports.
* **Partner app.** Restaurant staff sign in on a bound device, pick an authorized branch, and scan and confirm lunches (server-validated, idempotent). Also history, statistics, menus, the staff directory and a branch lunch switch.
* **User app.** Registration (B2C / B2B invitation), plans, promo and payment, discovery (list and map), eligibility, the 30-second QR code, history and profile. Azerbaijani with English and Russian.
* **Admin dashboard.** Every admin workflow, from restaurants, branches (map), menus, plans and menu assignment through promo codes, users, companies, subscriptions, payments, redemptions and settlements, to admins, roles and the audit log, plus a live metrics dashboard. Role-aware, with the refresh token in an httpOnly cookie.

## Prerequisites

* Docker 24+ with Compose v2
* Node.js 24+ and npm 11+ (local backend/admin development)
* Flutter 3.50+ (mobile apps), plus Android Studio / Xcode to run on devices
* `openssl` (secret generation)

## Quick start (everything in Docker)

```bash
scripts/setup-env.sh              # creates .env with random secrets and prints the admin login
docker compose up -d --build      # postgres, redis, migrate (one-shot), backend, admin, gateway
```

| URL | What |
| --- | --- |
| http://localhost:8090 | Admin dashboard (via the gateway) |
| http://localhost:8090/docs | Swagger UI |
| http://localhost:8090/health/ready | Readiness |
| http://localhost:3000 | Backend directly |

Sign in with `SEED_ADMIN_EMAIL` / `SEED_ADMIN_PASSWORD` from `.env`. The `migrate` service applies
migrations and seeds permissions, system roles and the first super admin (only when no admin exists).
Set `SEED_DEMO_DATA=true` before the first start to also get a demo catalogue, staff and a subscriber
(see [apps/backend/README.md](apps/backend/README.md#demo-data)).

## Start all applications (local development)

```bash
# 1. Infrastructure + secrets
scripts/setup-env.sh                                   # once: creates .env with random secrets
docker compose up -d postgres redis

# 2. Backend API (http://localhost:3000, Swagger at /docs)
cd apps/backend
npm ci && npm rebuild @prisma/engines
npm run db:migrate:deploy && npm run db:seed
npm run start:dev

# 3. Admin dashboard (http://localhost:5173, proxies /api to :3000)
cd apps/admin && npm ci && npm run dev

# 4. User app
cd apps/user-app && flutter pub get && cp config/dev.example.json config/dev.json
flutter run --dart-define-from-file=config/dev.json   # API_BASE_URL: 10.0.2.2 on the Android emulator

# 5. Partner app
cd apps/partner-app && flutter pub get && cp config/dev.example.json config/dev.json
flutter run --dart-define-from-file=config/dev.json
```

Demo data (`SEED_DEMO_DATA=true`):

* subscriber `user@example.com`;
* staff `cashier@greenfork.example` and `manager@harborgrill.example`.

All demo accounts use `SEED_DEMO_PASSWORD`. Admin sign-in uses `SEED_ADMIN_EMAIL` / `SEED_ADMIN_PASSWORD`.

## Verify everything

```bash
docker compose up -d postgres redis
scripts/verify.sh                          # lint, typecheck, build, unit + e2e, API path audit, flutter analyze + test
python3 scripts/audit-api-paths.py         # every client call exists in docs/api/openapi.json
LIVE_API_URL=http://localhost:3000/api/v1 scripts/live-acceptance.sh     # Scenarios A–G through all three clients (dev backend)
BASE_URL=http://localhost:8090 scripts/security-smoke.sh                 # HTTP security checks against a running stack
```

See [docs/testing](docs/testing/README.md) for what each layer covers.

## Environment variables

All variables are documented in [`.env.example`](.env.example). The backend validates them at
startup and refuses to start when one is missing or invalid.

| Variable | Required | Default | Purpose |
| --- | --- | --- | --- |
| `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` | compose | — | Database container |
| `REDIS_PASSWORD` | compose | — | Redis `requirepass` |
| `DATABASE_URL` | yes | — | PostgreSQL connection (host runs); compose builds it |
| `REDIS_URL` | yes | — | Redis connection (host runs); compose builds it |
| `JWT_ACCESS_SECRET` | yes | — | HS256 signing key, ≥ 32 chars |
| `QR_TOKEN_SECRET` | yes | — | QR HMAC key, ≥ 32 chars, different from the JWT secret |
| `PAYMENT_SANDBOX_WEBHOOK_SECRET` | yes | — | Signs sandbox payment webhooks, ≥ 32 chars |
| `PAYMENT_PROVIDER` | no | `sandbox` | Payment gateway adapter |
| `PAYMENT_PENDING_TTL_MINUTES` | no | 60 | Unpaid purchases are cancelled after this |
| `QR_TOKEN_TTL_SECONDS`, `QR_VERIFICATION_TTL_SECONDS` | no | 30, 60 | QR validity; time staff have to confirm after a scan |
| `GEOFENCE_RADIUS_METERS`, `GEO_MAX_ACCURACY_METERS`, `GEO_MAX_LOCATION_AGE_SECONDS`, `GEO_MAX_SPEED_KMH` | no | 200, 100, 60, 250 | Location checks |
| `PASSWORD_RESET_TTL_MINUTES`, `VERIFICATION_CODE_TTL_MINUTES`, `COMPANY_INVITATION_TTL_DAYS` | no | 30, 10, 14 | One-time code lifetimes |
| `NOTIFICATION_DELIVERY` | no | `log` | Email/SMS transport (`log` = development only) |
| `JOBS_ENABLED` | no | true | Subscription expiry / stale purchase job on this instance |
| `SEED_DEMO_DATA`, `SEED_DEMO_PASSWORD` | no | false | Demo catalogue and accounts |
| `JWT_ACCESS_TTL_SECONDS` | no | 900 | Access token lifetime |
| `JWT_REFRESH_TTL_DAYS` | no | 30 | Refresh token lifetime |
| `JWT_ISSUER`, `JWT_AUDIENCE` | no | business-lunch-platform / -clients | JWT `iss`/`aud` |
| `PORT`, `API_PREFIX` | no | 3000, `api/v1` | HTTP |
| `CORS_ORIGINS` | no | none | Comma-separated browser origins |
| `TRUST_PROXY` | no | false | Honour `X-Forwarded-*` (true behind the gateway) |
| `THROTTLE_TTL_MS`, `THROTTLE_LIMIT`, `AUTH_THROTTLE_LIMIT` | no | 60000, 120, 10 | Rate limits |
| `LOG_LEVEL`, `LOG_FORMAT` | no | `log`, `json` | Logging |
| `SWAGGER_ENABLED` | no | true (false when `NODE_ENV=production`) | Serve `/docs` |
| `ADMIN_COOKIE_SECURE` | no | true | `Secure` flag of the admin refresh-token cookie |
| `DEFAULT_CURRENCY` | no | USD | ISO-4217 fallback |
| `SEED_ADMIN_EMAIL`, `SEED_ADMIN_PASSWORD`, `SEED_ADMIN_NAME` | seed | — | First super admin (password ≥ 12 chars) |
| `VITE_API_BASE_URL` | admin build | `/api/v1` | Admin API base |
| Host ports: `POSTGRES_HOST_PORT`, `REDIS_HOST_PORT`, `BACKEND_HOST_PORT`, `GATEWAY_HOST_PORT` | no | 54320, 63790, 3000, 8090 | Bound to 127.0.0.1 only |

Mobile apps take `APP_ENV` and `API_BASE_URL` through `--dart-define(-from-file)`. The user app's Google
Maps key goes in native config (see its README).

## Repository layout

```
apps/
  backend/        NestJS API · prisma/ (schema, migrations) · src/ · test/ (e2e)
  admin/          React admin SPA · Dockerfile + nginx.conf
  user-app/       Flutter subscriber app
  partner-app/    Flutter restaurant staff app
infrastructure/
  nginx/          gateway config
  docker/         container notes
docs/             architecture · api · database · business-rules · security · testing · deployment
scripts/          setup-env.sh · verify.sh · live-acceptance.sh · security-smoke.sh · audit-api-paths.py
docker-compose.yml · .env.example
```
