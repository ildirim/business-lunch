# API

* **Interactive docs:** `/docs` (Swagger UI). **OpenAPI JSON:** `/docs/openapi.json` (snapshot in [`openapi.json`](openapi.json)).
* **Endpoint list:** [endpoints.md](endpoints.md), generated from the OpenAPI document (146 operations).
* Disable both with `SWAGGER_ENABLED=false`.

## Base URL and audiences

All business routes live under `/{API_PREFIX}` (default `/api/v1`). Probes are unversioned (`/health/live`, `/health/ready`).

| Audience | Sign-in | Route prefixes | Token type (`typ` claim) |
| --- | --- | --- | --- |
| Subscribers (user app) | `POST /auth/login` | `/auth`, `/users/me`, `/subscriptions`, `/restaurants`, `/branches`, `/menus`, `/qr`, `/payments/:id`, `/notifications` | `USER` |
| Restaurant staff (partner app) | `POST /partner/auth/login` | `/partner/*`, `POST /qr/verify` | `RESTAURANT_STAFF` |
| Platform administrators | `POST /auth/admin/login` | `/admin/*` | `ADMIN` |
| Payment providers | signature | `POST /payments/webhooks/:provider` | — |

A token of one audience is rejected by the others (`403 FORBIDDEN`), and each refresh endpoint only accepts its own audience's refresh tokens.

## Admin dashboard support

| Endpoint | Purpose |
| --- | --- |
| `GET /admin/menus?search&restaurantId&branchId&status&currency&assignableOnly` | Menus across all restaurants and branches (restaurant → branch → menu), used by the plan menu selector. `assignableOnly=true` returns only active menus of active branches and restaurants |
| `GET /admin/reports/dashboard` | Totals (users, B2C/B2B, active subscribers, restaurants, branches, active menus, redemptions), current-month revenue, outstanding restaurant payouts, and chart series: 12 months of revenue, 30 days of redemptions, active subscriptions by plan, top restaurants, B2C/B2B split |
| `GET /admin/payments` | Each row includes the subscription's list price, promo discount and promo code |

## User app support

| Endpoint | Purpose |
| --- | --- |
| `GET /restaurants` | Each row includes `nearestBranch` (name, address, coordinates, lunch window), `distanceMeters`, `eligibleMenuCount`, `eligibleMenusAvailableNow` and `servingLunchNow`. The response carries a `context` with the caller's active plan |
| `GET /subscriptions/plans?menuId=` | Plans on sale that include a menu (upgrade options for a menu outside the current plan) |
| `POST /subscriptions/me/pending/cancel` | Cancels the caller's purchase that is still waiting for payment (`404 NO_PENDING_PURCHASE`, `409 PURCHASE_NOT_PENDING`) |
| `GET /users/me/redemptions?from&to&restaurantId&status` | Lunch history with restaurant, branch, menu snapshot, date and time. `from`/`to` are calendar dates (`YYYY-MM-DD`) |

## Partner app support

| Endpoint | Purpose |
| --- | --- |
| `GET /partner/qr/activity?from&to&branchId` | Scan outcomes (`verified`, `rejected`, `confirmed`, `confirmRejected`) over branch-local dates, failures by error code, and codes waiting for confirmation right now. Needs `redemptions:read` |
| `GET /partner/statistics` | Also returns `topMenus` (most redeemed menus in the period) |
| `GET /partner/redemptions?lunchMenuId=` | Filter history by menu |
| `GET /partner/branches/:id/menus` | Each menu carries `availability {availableNow, reasons, branchLocalTime}` |
| `PATCH /partner/branches/:id/lunch-availability {isLunchAvailable}` | OWNER/MANAGER (`branches:operate`). Pauses or resumes lunch service at the branch. Audited; the branch's other staff get an in-app notification |
| `GET /partner/staff`, `GET /partner/staff/:id` | Read-only staff directory (`staff:read`: OWNER sees the restaurant, MANAGER sees their branches) |

## Response envelope

```json
{ "success": true, "data": { "…": "…" }, "requestId": "4f6c…", "timestamp": "2027-03-10T12:00:00.000Z" }
```

```json
{
  "success": false,
  "error": { "code": "LOCATION_OUT_OF_RANGE", "message": "You must be at the restaurant to use this lunch.", "details": { "distanceMeters": 251.4, "maxDistanceMeters": 200 } },
  "requestId": "4f6c…",
  "path": "/api/v1/qr/generate",
  "timestamp": "2027-03-10T12:00:00.000Z"
}
```

`error.code` is stable and machine-readable. `message` is for humans. `204` responses have no body.

## Pagination, filtering, sorting

Every list endpoint accepts `page` (≥ 1, default 1), `pageSize` (1–100, default 20), `sortOrder` (`asc`|`desc`, default `desc`), `search` (free text), an endpoint-specific `sortBy` whitelist and filters (status, ids, date ranges). It returns:

```json
{ "items": [], "page": 1, "pageSize": 20, "total": 57, "totalPages": 3 }
```

Unknown query or body fields are rejected (`400 VALIDATION_FAILED`).

## Data formats

* **Money:** decimal **strings** (`"14.90"`, responses may omit trailing zeros: `"14.9"`) plus a `currency` (ISO-4217). Never floats.
* **Instants:** ISO-8601 UTC. **Branch-local dates:** `YYYY-MM-DD`. **Local times:** `HH:mm` (24 h).
* **Weekdays:** ISO numbers, 1 = Monday … 7 = Sunday.
* **Coordinates:** decimal degrees (numbers).

## Headers

| Header | Direction | Purpose |
| --- | --- | --- |
| `Authorization: Bearer <accessToken>` | request | Authentication |
| `X-Request-Id` | both | Correlation id (a well-formed incoming value is adopted, otherwise generated). Always echoed |
| `X-Device-Id` | request | User app: installation id of the bound device. Partner app: scanner device id used at sign-in |
| `X-Device-Secret` | request | User app: secret returned once by `POST /users/me/devices`. Required by `POST /qr/generate` |
| `Idempotency-Key` | request | `POST /subscriptions/purchase`: a retry with the same key returns the original purchase |
| `X-Sandbox-Signature` | request | Sandbox payment webhooks: `t=<unix>,v1=<hex HMAC-SHA256("<t>.<raw body>")>` |
| `Retry-After` | response | Seconds to wait after a 429 |

## Authentication flows

* **Access token:** JWT HS256, 15 min. **Refresh token:** opaque, 30 days, single use (rotated on every refresh). Reusing a spent refresh token revokes the whole session.
* **Logout:** `POST …/logout` with the refresh token. It revokes the session; its access tokens stop working immediately.
* **Admin cookie session (`session: "cookie"`):** the admin dashboard signs in with `POST /auth/admin/login {email, password, session: "cookie"}`. The refresh token is then **not** returned in the body. It is set as an `httpOnly`, `Secure`, `SameSite=Strict` cookie (`bl_admin_rt`, path `/api/v1/auth/admin`). `POST /auth/admin/refresh` and `/logout` accept that cookie when the body has no token. A rejected cookie is cleared. The access token stays in memory, so no token is stored in `localStorage` or `sessionStorage`. `ADMIN_COOKIE_SECURE` (default `true`) controls the `Secure` flag; browsers accept Secure cookies on `http://localhost`.
* **Forgot/reset password** (all three audiences): the request always answers `202` (no account enumeration). The 32-byte single-use code expires after `PASSWORD_RESET_TTL_MINUTES`. A reset signs the account out everywhere.
* **Email / phone verification** (users): `POST /auth/verification/send {channel}` then `POST /auth/verification/confirm {channel, code}`. The 6-digit code allows at most 5 attempts and 5 sends per hour.
* **Device binding** (users): `POST /users/me/devices {deviceId, platform, password}` re-authenticates with the password. It binds the current session to the device, revokes the previous device and signs every other session out. It returns `deviceSecret` once.
* **B2B registration:** `POST /auth/register` with `invitationCode`. The code must have been sent to the same email address by a verified company. Existing users call `POST /users/me/company-invitations/accept`.

## Subscription purchase and payments

1. `POST /subscriptions/validate-promo-code {code, planId}` (optional preview, `200` with `valid: true|false`).
2. `POST /subscriptions/purchase {planId, promoCode?}`. Returns `subscription` (`PENDING_PAYMENT`), `payment` (`PENDING`, `providerReference`, `checkoutUrl`) and `requiresPayment`.
3. The client pays with the provider. **The API never trusts the client's success signal.**
4. The provider calls `POST /payments/webhooks/:provider`. After signature verification, idempotent per event id, a `payment.succeeded` event with a matching amount marks the payment `SUCCEEDED` and activates the subscription. `payment.failed` cancels it and releases the promo code. `refund.succeeded` tracks partial and full refunds.
5. `GET /subscriptions/me` shows the active subscription with usage and remaining lunches, plus any pending purchase.

When nothing is left for the user to pay (100% promo, or `COMPANY_PAYS_100` with an active corporate billing account), the subscription activates in the purchase transaction.

Development only (`PAYMENT_PROVIDER=sandbox`, `NODE_ENV` ≠ production): `POST /payments/:id/sandbox/complete {outcome}` makes the sandbox gateway send its signed webhook.

## QR redemption

| Step | Who | Call | Result |
| --- | --- | --- | --- |
| 1 | User | `POST /qr/generate {branchId, lunchMenuId, location}` + device headers | `qrPayload` (render as QR), `expiresAt` = now + 30 s |
| 2 | Staff | `POST /partner/qr/scan {qrPayload, branchId, scannerLocation}` + `X-Device-Id` | `status: VERIFIED`, `verificationId`, `verificationExpiresAt`, customer display name, restaurant, branch, menu with items, plan, remaining lunches |
| 3 | Staff | `POST /partner/qr/confirm {verificationId}` + `X-Device-Id` | `status: REDEEMED` + immutable redemption record. Retrying the same verification returns the same redemption with `replayed: true` |
| — | User | `GET /qr/status/:tokenId` | `ACTIVE`, `SCANNED`, `PROCESSING`, `REDEEMED`, `EXPIRED`, `REVOKED` or `FAILED` |
| — | Staff | `POST /qr/verify` (same body as scan) | Read-only dry run: `{valid, code?, message?}` |

`location` / `scannerLocation`: `{ latitude, longitude, accuracyMeters, capturedAt, isMocked? }`.

## Error codes

| HTTP | Codes |
| --- | --- |
| 400 | `VALIDATION_FAILED`, `QR_INVALID`, `INVALID_RESET_TOKEN`, `INVALID_VERIFICATION_CODE`, `INVALID_WEBHOOK_SIGNATURE`, `INVALID_TIME_WINDOW`, `INVALID_LUNCH_WINDOW`, `ORIGIN_REQUIRED`, `PAYMENT_REFERENCE_REQUIRED` |
| 401 | `MISSING_CREDENTIALS`, `INVALID_ACCESS_TOKEN`, `SESSION_REVOKED`, `ACCOUNT_INACTIVE`, `INVALID_CREDENTIALS`, `INVALID_REFRESH_TOKEN`, `REAUTHENTICATION_FAILED` |
| 403 | `FORBIDDEN`, `MISSING_PERMISSION`, `DEVICE_NOT_VERIFIED`, `NO_ACTIVE_SUBSCRIPTION`, `MENU_NOT_IN_PLAN`, `BRANCH_NOT_AUTHORIZED`, `SCANNER_DEVICE_NOT_AUTHORIZED`, `STAFF_ACCESS_DISABLED` |
| 404 | `NOT_FOUND`, `*_NOT_FOUND` (also returned for resources outside a staff member's scope) |
| 409 | `ACCOUNT_EXISTS`, `SUBSCRIPTION_ALREADY_ACTIVE`, `QR_ALREADY_USED`, `QR_ALREADY_SCANNED`, `INVALID_VERIFICATION`, `REDEMPTION_IN_PROGRESS`, `REDEMPTION_ALREADY_SETTLED`, `INVALID_SETTLEMENT_TRANSITION`, `UNIQUE_CONSTRAINT_VIOLATION` |
| 410 | `QR_EXPIRED`, `QR_REVOKED`, `VERIFICATION_EXPIRED` |
| 422 | `LOCATION_OUT_OF_RANGE`, `LOCATION_MOCKED`, `LOCATION_ACCURACY_INVALID`, `LOCATION_ACCURACY_TOO_LOW`, `LOCATION_STALE`, `LOCATION_TIMESTAMP_IN_FUTURE`, `LOCATION_IMPOSSIBLE_TRAVEL`, `LUNCH_NOT_AVAILABLE`, `MENU_NOT_AT_BRANCH`, `QR_BRANCH_MISMATCH`, `DAILY_LIMIT_REACHED`, `MONTHLY_LIMIT_REACHED`, `TOTAL_LIMIT_REACHED`, `SUBSCRIPTION_NOT_ACTIVE`, `PLAN_NOT_AVAILABLE`, `PROMO_*`, `INVALID_INVITATION`, `COMPANY_NOT_ACTIVE`, `COMPANY_BILLING_NOT_CONFIGURED`, `MENUS_NOT_ELIGIBLE`, `PLAN_HAS_NO_MENUS`, `LAST_SUPER_ADMIN` |
| 429 | `TOO_MANY_REQUESTS`, `TOO_MANY_VERIFICATION_REQUESTS` |
| 502 | `PAYMENT_PROVIDER_ERROR` |

## Rate limits

Refresh endpoints use the default bucket. Refresh tokens are unguessable and single-use, and the strict sign-in budget would log out several admins sharing one office IP whenever they reloaded the page.


| Bucket | Default | Key |
| --- | --- | --- |
| `default` (also token refresh) | 120 requests / 60 s per route | principal (IP when anonymous) |
| `auth`: sign-in, register, forgot/reset password, device binding, verification | 10 / 60 s per route | client IP |
| Gateway (Nginx) | 30 r/s, burst 60 | client IP |
