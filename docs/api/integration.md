# Client integration

How the three clients use the API, and how this alignment is checked.

## Endpoints

All three clients only call operations that exist in the OpenAPI document. `python3 scripts/audit-api-paths.py` extracts every call from the admin (`src/api/*.ts`), the user app and the partner app (`lib/**/data/*_repository.dart`, plus the refresh calls), and fails if one is missing.

The last audit checked 85 admin, 31 user-app and 19 partner-app calls with no mismatch. Operations no client uses:

* `GET /admin/reports/overview` and `GET /admin/notifications`: available for integrations.
* `GET /partner/redemptions/:id` and `GET /restaurants/:id/branches`: the apps get the same data from list and detail endpoints.

## Requests and responses

Request bodies are validated with `forbidNonWhitelisted`, so a field the API doesn't know is a 400, not silently ignored. The live acceptance run sends what each client actually sends and parses what the API actually returns:

* the admin's form schemas and `to…Body` builders (`features/*/…Form.ts`, `menuSchema.ts`, `planSchema.ts`, `promoSchema.ts`);
* the Flutter apps' Freezed models.

See [testing](../testing/README.md#live-cross-application-acceptance-run).

## Authentication and sessions

| Client | Sign-in | Access token | Refresh | Device |
| --- | --- | --- | --- | --- |
| Admin | `POST /auth/admin/login {session: "cookie"}` | Memory only | `POST /auth/admin/refresh` with the httpOnly cookie; single flight; 401 → sign-in | — |
| User app | `POST /auth/login {login, password, deviceId}` | Keychain / Keystore | `POST /auth/refresh {refreshToken}`; single flight; `SESSION_REVOKED` / `ACCOUNT_INACTIVE` end the session without refreshing | `X-Device-Id` always; `X-Device-Secret` on `/qr/generate` (from `POST /users/me/devices`) |
| Partner app | `POST /partner/auth/login {login, password, deviceId}` | Keychain / Keystore | `POST /partner/auth/refresh {refreshToken}`; single flight | `X-Device-Id` always (scans only accepted from the sign-in device) |

Refresh tokens are single use and rotated, so each client shares one in-flight refresh between concurrent 401s. Reusing a spent token revokes the whole session.

## Pagination

Every list returns `{items, page, pageSize, total, totalPages}` and accepts `page`, `pageSize` (≤ 100), `sortOrder` and endpoint-specific filters.

* The admin keeps list state in the URL.
* Both apps use infinite scroll with a "load more" fallback. They stop at `page == totalPages`, and a failed page can be retried without losing loaded rows.

## Errors

The API always answers `{success: false, error: {code, message, details?}, requestId}`. Each client maps `code` centrally:

| Client | Mapping | Behaviour |
| --- | --- | --- |
| Admin | `toApiError` → `ApiError(status, code, message)` | Toasts and inline messages; 401 → refresh → sign-in; 403 page |
| User app | `core/errors/error_messages.dart` | Azerbaijani (en/ru) message plus recovery action (retry, settings, choose plan, confirm device, sign in) |
| Partner app | `core/errors/error_messages.dart` | Azerbaijani (en/ru) message plus action; scan failures shown on the result panel |

Network failures map to `NO_INTERNET` / `TIMEOUT` (apps) or `NETWORK_ERROR` (admin). `429` responses carry `Retry-After`.
