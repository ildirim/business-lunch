# API

Base path `/api/v1`. The complete, current reference is Swagger UI at `/docs`. It describes requests in
full; response bodies are described here only by their envelope.

## Format

```json
{ "success": true, "data": {}, "meta": { "page": 1, "pageSize": 20, "total": 57, "totalPages": 3 },
  "requestId": "…", "timestamp": "…" }
```

```json
{ "success": false,
  "error": { "code": "QR_EXPIRED", "message": "This code has expired, ask for a new one", "details": null },
  "requestId": "…", "timestamp": "…" }
```

- `meta` is present on paged lists. Use `?page=` and `?pageSize=` (at most 100).
- Branch on `error.code`. Messages may change.
- Money is an integer in minor units with a currency: `{ "priceMinor": 9900, "currency": "USD" }` is 99.00 USD.
- Times are ISO 8601 in UTC. Coordinates are decimal strings.
- Unknown input fields are refused.

| Status | Meaning |
| --- | --- |
| 400 | `VALIDATION_FAILED`, with the fields in `details` |
| 401 | Not signed in, or the session ended. Refresh once, then sign in again |
| 403 | Wrong account type, missing permission, wrong branch, device cooldown |
| 404, 409 | Not found; conflicts such as `QR_ALREADY_USED`, `ALREADY_SUBSCRIBED` |
| 422 | A business rule says no |
| 429 | `RATE_LIMITED` or `TOO_MANY_LOGIN_ATTEMPTS` |
| 500, 503 | `INTERNAL_ERROR`; `SERVICE_UNAVAILABLE` from the readiness probe |

## Sessions

| Account | Sign in | Refresh |
| --- | --- | --- |
| User | `POST /auth/user/register`, `/auth/user/login` | `POST /auth/user/refresh` with the token in the body |
| Restaurant staff | `POST /auth/partner/login` | `POST /auth/partner/refresh` with the token in the body |
| Administrator | `POST /auth/admin/login` | `POST /auth/admin/refresh`, token in a cookie |

Send `Authorization: Bearer <accessToken>`. Store the new refresh token after every refresh: the old one
stops working. `POST /auth/logout` and `GET /auth/me` work for all three.

## Areas

| Prefix | For | Contents |
| --- | --- | --- |
| `/companies/register` | everyone | Company application |
| `/user/…` | users | `plans`, `subscription`, `menus`, `qr-tokens`, `redemptions`, `notifications` |
| `/partner/…` | staff | `redemptions` (scan and history), `menus`, `settlements` |
| `/admin/…` | administrators | Everything else, each route with its permission |

## A lunch

```mermaid
sequenceDiagram
  participant U as User app
  participant A as API
  participant P as Partner app
  U->>A: POST /user/qr-tokens {menuId}
  A-->>U: token, 90 seconds
  P->>P: scans the code
  P->>A: POST /partner/redemptions {token}
  A->>A: one transaction: lock, check all rules, record, audit
  A-->>P: guest and menu, or the reason to refuse
  U->>A: GET /user/qr-tokens/:id
  A-->>U: USED
```

If the answer to a scan is lost, scanning again returns `QR_ALREADY_USED` with `details.usedAt`. The lunch
is never counted twice.

## Health

`/health/live` and `/health/ready` are outside `/api/v1`. On success they answer without the envelope. The
readiness probe answers 503 when PostgreSQL or Redis is down.
