# Business Lunch Platform

Subscribers buy a plan, show a QR code at a partner restaurant and get lunch. The platform pays the
restaurant an agreed amount for every lunch served.

| Folder | What it is |
| --- | --- |
| [`apps/backend`](apps/backend) | REST API: NestJS 12, PostgreSQL 18, Prisma 7, Redis 8 |
| [`apps/admin`](apps/admin) | Admin dashboard: React 19, Vite, Ant Design |
| [`apps/user-app`](apps/user-app) | Subscriber app: Flutter |
| [`apps/partner-app`](apps/partner-app) | Restaurant app: Flutter |
| [`infrastructure`](infrastructure) | Dockerfiles and nginx configuration |
| [`docs`](docs) | [Architecture](docs/architecture/README.md), [API](docs/api/README.md), [database](docs/database/README.md), [business rules](docs/business-rules/README.md) |
| [`scripts`](scripts) | Create `.env`, smoke test |

## Start everything with Docker

Needs Docker with Compose, and OpenSSL.

```bash
./scripts/generate-env.sh          # creates .env with random secrets
# In .env, set BOOTSTRAP_ADMIN_EMAIL and check BUSINESS_TIMEZONE (Asia/Baku).
docker compose up --build -d
```

| Address | What |
| --- | --- |
| http://localhost:8080 | Dashboard. Sign in with `BOOTSTRAP_ADMIN_EMAIL` and `BOOTSTRAP_ADMIN_PASSWORD` from `.env` |
| http://localhost:8080/docs | Swagger UI (`/docs/openapi.json` for the document) |
| http://localhost:8080/health/ready | Readiness: PostgreSQL and Redis answer |

Compose applies database migrations and installs roles and permissions before the API starts.

Check that the whole flow works. This **creates demo records that stay**, so do not run it in production:

```bash
ADMIN_EMAIL=... ADMIN_PASSWORD=... node scripts/smoke-test.mjs --yes
```

## Develop

Needs Node.js 24.15 or later (the backend tests do not run on Node 22) and Flutter 3.50.

```bash
docker compose up -d postgres redis

cd apps/backend
npm ci
npm run db:migrate
npm run build
# Creates roles and the first administrator. These two variables are read from the shell, not .env.
BOOTSTRAP_ADMIN_EMAIL=you@example.com BOOTSTRAP_ADMIN_PASSWORD='at least 12 characters' npm run db:bootstrap
npm run start:dev                  # http://localhost:3000

cd ../admin
npm ci
npm run dev                        # http://localhost:5173, forwards /api to port 3000
```

For the mobile apps see their READMEs.

## Test

```bash
cd apps/backend
npm run lint && npm run typecheck && npm test
# End to end. Creates a database for each run and drops only that one.
TEST_DATABASE_URL=postgresql://USER:PASSWORD@localhost:5432/postgres \
TEST_REDIS_URL=redis://:PASSWORD@localhost:6379/1 npm run test:e2e

cd ../admin       && npm run lint && npm test && npm run build
cd ../user-app    && flutter analyze && flutter test
cd ../partner-app && flutter analyze && flutter test
```

## Environment variables

`.env.example` lists every variable with a comment. The API refuses to start when one is missing or
malformed and names it.

| Variable | Default | Meaning |
| --- | --- | --- |
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | required | Database account (Compose) |
| `REDIS_PASSWORD` | required | Redis password (Compose) |
| `DATABASE_URL`, `REDIS_URL` | required | Connections, when the API runs outside Compose |
| `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET` | required | Two different secrets of 32+ characters |
| `JWT_ACCESS_TTL_SECONDS`, `JWT_REFRESH_TTL_SECONDS` | 900, 2592000 | Token lifetimes |
| `BOOTSTRAP_ADMIN_EMAIL`, `BOOTSTRAP_ADMIN_PASSWORD` | first start only | First administrator |
| `BUSINESS_TIMEZONE` | `UTC` | Timezone of menu hours, daily limits and settlement days |
| `QR_TOKEN_TTL_SECONDS` | 90 | Lifetime of a lunch code |
| `DEVICE_REBIND_COOLDOWN_HOURS` | 24 | Wait between two device changes |
| `RATE_LIMIT_PER_MINUTE`, `AUTH_RATE_LIMIT_PER_MINUTE` | 120, 20 | Requests per address |
| `CORS_ORIGINS` | empty | Extra browser origins |
| `TRUST_PROXY_HOPS` | 0, Compose: 1 | Reverse proxies in front of the API |
| `COOKIE_SECURE` | `true` | `false` only for plain HTTP on a developer machine |
| `SWAGGER_ENABLED` | `false` | Publishes `/docs` |
| `LOG_LEVEL`, `PORT` | `info`, 3000 | |

`.env.example` turns `SWAGGER_ENABLED` on and `COOKIE_SECURE` off for local use.

## Before production

1. Put TLS in front of the `web` container and set `COOKIE_SECURE=true`, `SWAGGER_ENABLED=false`.
2. Set `TRUST_PROXY_HOPS` to the real number of proxies. Too high lets callers fake their address.
3. Remove `BOOTSTRAP_ADMIN_PASSWORD` from `.env` after the first start.
4. Back up PostgreSQL. Redis holds only short-lived counters.

## Known limitations

- **No online payment.** No payment provider was specified, so an administrator records money received
  elsewhere and activates the plan. The apps say so instead of showing a buy button.
- **No corporate invoicing.** The company's part of a payment is recorded as owed (`AWAITING_INVOICE`).
- **No refunds.** Cancelling a subscription does not return money.
- **No e-mail, SMS or push.** Addresses are not verified, there is no password reset, and notifications
  appear only inside the user app.
- **The dashboard covers daily work, not every endpoint.** Administrators, roles, promo codes, menu items
  and edits of existing records are available through the API only.
- **Dependency override.** `apps/backend/package.json` raises `effect` and `mysql2`, which Prisma 7 pins to
  versions with known vulnerabilities. Remove the override once Prisma updates them.
- **English only** in the dashboard and the apps.
- **Mobile store builds need your accounts**: signing keys, icons and an Apple team are not included.
