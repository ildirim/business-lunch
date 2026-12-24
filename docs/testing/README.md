# Testing and QA

## Test layers

| Layer | Where | What it proves | Run |
| --- | --- | --- | --- |
| Backend unit | `apps/backend/src/**/*.spec.ts` (76) | Domain rules (periods, availability, limits, geofence, promo, allocation, settlement), codec, hashing, guards, config, rate-limit storage | `npm test` |
| Backend integration | `apps/backend/test/*.e2e-spec.ts` (83) | The full app over HTTP against an isolated PostgreSQL `<db>_test` and Redis, with a controllable clock and captured notifications | `npm run test:e2e` |
| Admin component / workflow | `apps/admin/src/**/*.test.tsx` (24) | API client (memory token, cookie refresh), session restore, permission gating, forms, plan menu assignment, settlement workflow, audit log | `npm test` |
| User app | `apps/user-app/test` (80) | Real repositories and `ApiClient` against an HTTP fake: auth, navigation, discovery, eligibility, QR, location errors, subscriptions, promo, payment status, history | `flutter test` |
| Partner app | `apps/partner-app/test` (64) | Real repositories against an HTTP fake: auth, branch selection, staff authorization, the scanner workflow (expired, duplicate, wrong branch, concurrency, idempotent confirm), history, statistics | `flutter test` |
| **Live cross-app acceptance** | `scripts/live-acceptance.sh` | Scenarios A–G across the three clients' real code against a running backend (see below) | see below |
| API path audit | `scripts/audit-api-paths.py` | Every endpoint the three clients call exists in the OpenAPI document with that method | `python3 scripts/audit-api-paths.py` |
| HTTP security smoke | `scripts/security-smoke.sh` | Headers, CORS, auth envelope, body limit, unknown fields, sign-in rate limit | `BASE_URL=http://localhost:8090 scripts/security-smoke.sh` |

`scripts/verify.sh` runs lint, typecheck, build and the unit, integration and Flutter tests in one go.

## Backend integration suites

| Suite | Covers |
| --- | --- |
| `auth` | Registration (B2C, B2B with invitation), login, refresh rotation and reuse, logout, reset, verification, device binding, partner auth, RBAC |
| `catalog` | Restaurant, branch, menu and item CRUD; plans and menu eligibility; discovery |
| `subscriptions` | Purchase, webhook-only activation, amount mismatch, failure, idempotency, promo validation and concurrency, B2B 50/50 and company-paid allocation, expiry |
| `qr-redemption` | Device binding, generation guards, geofence, scan → confirm, 30 s expiry, replay, simultaneous scans, staff and branch authorization, limits, settlements, statistics |
| `admin-dashboard-support`, `user-app-support`, `partner-app-support` | Endpoints added for each client |
| `security-and-fraud` | IDOR (payments, subscriptions, redemptions, notifications, QR status, partner data), ADMIN vs SUPER_ADMIN, QR consistency and rollback, expired subscription, eligibility re-check, Redis loss, geofence 199/201 m, invalid coordinates, moved branch, B2B 100% employee allocation, invalid invitations, injection strings, unknown fields, body limit |

## Live cross-application acceptance run

`scripts/live-acceptance.sh` drives the business scenarios through the **clients' own code**, so request and response shapes are checked against the real API:

* the admin's API client and form-to-request builders;
* the user app's repositories and `ApiClient`;
* the partner app's repositories.

| Stage | Client | Scenarios |
| --- | --- | --- |
| 1 | Admin (`apps/admin/src/live/onboarding.live.test.ts`) | **A:** restaurant (onboarding → active), 2 branches with coordinates, Standard and Premium menus per branch with regular price and payout, items, activation, staff. **B:** Standard and Premium 1-month plans with menu assignment, a draft menu refused (`MENUS_NOT_ELIGIBLE`), a promo code |
| 2 | User app (`test/live/subscribe_and_generate_live_test.dart`) | **C:** two B2C users register, bind a device, log in, view plans, preview the promo, purchase (idempotent), the sandbox provider sends its signed webhook, the backend activates, the details are checked. **D:** discovery → restaurant → branch → eligibility badges → upgrade plans. **E:** a Premium menu on the Standard plan is refused (`MENU_NOT_IN_PLAN`) with no redemption; 400 m away is refused. QR codes (30 s, no personal data) |
| 3 | Partner app (`test/live/redeem_live_test.dart`) | **D:** cashiers sign in and see only their branch. Wrong branch, unauthorized branch and forged code are refused. Scan → verified details → held code can't be re-scanned → confirm → retry returns the same redemption → replay refused. Partner history and activity; cashier statistics refused |
| 4 | User app (`test/live/after_redemption_live_test.dart`) | **D:** QR status `REDEEMED`, history entry, daily limit reached |
| 5 | Admin (`src/live/settlement.live.test.ts`) | **D/G:** redemptions with correct payout snapshots, settlement generation and total, review, `PAID` needs a reference, approve → paid, duplicate generation creates nothing, settled redemptions can't be cancelled |

Requirements: a backend in **development** mode with `PAYMENT_PROVIDER=sandbox` (the sandbox webhook route does not exist in production), plus PostgreSQL and Redis.

```bash
docker compose up -d postgres redis
cd apps/backend && npm run build && PORT=3000 NODE_ENV=development node dist/main.js &
cd ../.. && LIVE_API_URL=http://localhost:3000/api/v1 scripts/live-acceptance.sh
```

Each run creates its own restaurant, users and staff (unique names), so it can be repeated. It uses about 10 sign-ins per route; wait a minute between runs or raise `AUTH_THROTTLE_LIMIT` in development.

**Scenario F (B2B)** can't run live: the invitation code is delivered only by email. It is covered by the integration suites:

* registration with a valid invitation, a wrong code, and a code for another email;
* `USER_PAYS_100`, `SPLIT_50_50` and `COMPANY_PAYS_100`;
* a missing billing account;
* allocations always adding up to the total;
* fallback after an employee is removed.

## Notes

* `flutter test` fails when the project path contains parentheses (a Flutter tool bug). Run the Flutter tests from a copy at a path without them; `flutter analyze` and builds are unaffected.
* Backend integration tests never touch development data: they create, migrate and truncate `<database>_test`.
