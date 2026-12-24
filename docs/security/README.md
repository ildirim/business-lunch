# Security

This document describes the platform's security controls and the findings of the Prompt 6 audit, with the tests that verify each control. It also covers the limits of the location-based anti-fraud checks.

## Threat model in brief

| Actor | Wants to | Main controls |
| --- | --- | --- |
| Subscriber | Eat more lunches than the plan allows, eat at a menu the plan doesn't include, share a code, redeem remotely | Server-issued 30 s single-use signed QR bound to user, subscription, branch, menu and device. Limits re-checked under a row lock. Plan eligibility re-checked at generation, scan and confirmation. 200 m geofence on both phones |
| Restaurant staff | Redeem without a customer, at another branch or restaurant, twice, or read other restaurants' data | The customer's fresh code is required. Scans only come from the device the staff member signed in on. Branch and restaurant scope on every query. Two-step scan/confirm with atomic state. Scan log and suspicious-activity audit |
| Administrator | Escalate privileges | Permission-based RBAC loaded from the database on every request. Only `SUPER_ADMIN` holds `admin-users:write` and `roles:write`. The last super admin is protected. All changes audited |
| External attacker | Take over accounts, inject, scrape | Argon2id, rate limits, rotating single-use refresh tokens with reuse detection, strict validation, parameterized SQL, CORS allow-list, security headers |

## Controls

| Area | Implementation | Verified by |
| --- | --- | --- |
| Password storage | Argon2id (19 MiB, t=2). Constant-time dummy verification for unknown accounts. Policy ≥ 10 chars with letters and digits. Rehash on parameter change | `auth.e2e-spec`, unit tests |
| Authentication | HS256 JWT (15 min, `iss`/`aud`, `typ` per audience). Opaque refresh tokens stored as SHA-256, rotated on every use; reuse revokes the session family. Every request checks that the session is still live, so logout and revocation are immediate | `auth.e2e-spec` (rotation, reuse, logout) |
| Audience separation | A user token can't call admin or partner APIs, and the reverse (403) | `auth.e2e-spec`, `security-and-fraud.e2e-spec` |
| Authorization / RBAC | `@AllowPrincipals` + `@RequirePermissions` on every route. Global guards: JWT → throttle → permissions. Staff permissions per role (OWNER, MANAGER, CASHIER) | `auth.e2e-spec` RBAC, `security-and-fraud.e2e-spec` (ADMIN vs SUPER_ADMIN), `partner-app-support.e2e-spec` |
| Object-level access (IDOR) | User queries always filter by the principal's id. Staff queries filter by restaurant and assigned branches; out-of-scope ids answer 404 | `security-and-fraud.e2e-spec` (payments, subscriptions, redemptions, notifications, QR status, partner redemptions, branches, statistics) |
| SQL injection | Prisma query builder. The few raw queries are tagged templates (parameterized); there is no `$queryRawUnsafe` | Code review; SQL metacharacters tested as data in `security-and-fraud.e2e-spec` |
| Input validation | Global `ValidationPipe` (`whitelist`, `forbidNonWhitelisted`). DTOs for every body and query. `ParseUUIDPipe` on ids. 1 MB body limit | e2e suites, `scripts/security-smoke.sh` |
| XSS | The API returns JSON only. React and Flutter render text (no `dangerouslySetInnerHTML`, no HTML popups). The admin's CSP allows only same-origin scripts. Audit details are shown as text | Code review, admin `AuditLogPage.test` |
| CSRF | APIs authenticate with bearer tokens, not cookies. The only cookie (admin refresh) is `httpOnly`, `Secure`, `SameSite=Strict`, scoped to `/api/v1/auth/admin`. Credentialed cross-origin calls need an allow-listed origin | `admin-dashboard-support.e2e-spec`, smoke script |
| File uploads | None. Logos and images are `https` URLs validated by the API; nothing is stored or served from user uploads | Code review |
| Token handling | Admin access token in memory only. User and partner tokens in the Keychain / Android Keystore. The QR device secret is stored hashed server-side and returned once. Logs strip query strings and never record headers or bodies | Code review, Flutter tests |
| Rate limiting | Redis-backed fixed window shared by all instances: 120/min per principal (IP when anonymous). Sign-in, registration, reset, verification and device binding are limited to 10/min per IP. The gateway also limits per IP. `429` carries `Retry-After` | `scripts/security-smoke.sh`, throttler unit tests |
| CORS | Explicit origin allow-list (`CORS_ORIGINS`); no wildcard with credentials | Smoke script |
| Headers | `helmet` (HSTS, nosniff, frame and referrer policies), no `X-Powered-By`. The gateway adds a CSP for the admin SPA | Smoke script |
| Information exposure | Errors return `{code, message}`; internal errors become a generic 500 (the stack is logged with the request id). Staff see masked customer names ("Aysel M."). The QR payload holds only ids, a nonce and the expiry. Swagger is off by default in production | e2e suites, smoke script |
| Payments | Activation only from webhooks with a verified signature and a matching amount. Idempotent events. No client-side "paid" path. The sandbox completion route doesn't exist in production | `subscriptions.e2e-spec` |
| Audit | Append-only `audit_logs` (trigger): sign-ins and failures, all admin changes, redemptions, settlements, branch operations, forged and wrong-branch scans, suspicious locations and scan bursts. Browsable in the admin **Audit log** | e2e suites |

## QR fraud controls

| Attack | Result | Test |
| --- | --- | --- |
| Show an expired code (older than 30 s) | `QR_EXPIRED` | `qr-redemption`: "expires exactly 30 seconds after generation" |
| Reuse a redeemed code | `QR_ALREADY_USED`, also after its Redis state has expired | `qr-redemption`, `security-and-fraud` |
| Forge or alter a code | `QR_INVALID` (HMAC), audited | `qr-redemption`, live run |
| Redeem at another branch / restaurant | `QR_BRANCH_MISMATCH` / `BRANCH_NOT_AUTHORIZED` | `qr-redemption`, `security-and-fraud`, live run |
| Use another user's device secret | Refused (device bound to the session) | `qr-redemption`, `security-and-fraud` |
| Subscription expired after generation | `SUBSCRIPTION_NOT_ACTIVE` at scan | `security-and-fraud` |
| Menu not (or no longer) in the plan | `MENU_NOT_IN_PLAN` at generation, scan and confirmation | `qr-redemption`, `security-and-fraud`, live run |
| Customer more than 200 m away (or scanner) | `LOCATION_OUT_OF_RANGE` with the distance | `qr-redemption`, `security-and-fraud` (199 m / 201 m), live run (400 m) |
| Exceed daily / monthly / total limit | `*_LIMIT_REACHED`, re-counted under a row lock at confirmation | `qr-redemption`, `security-and-fraud`, live run |
| Two staff scan or confirm at once | Exactly one succeeds | `qr-redemption`: "lets only one of many simultaneous scans and confirmations win" |
| Lost confirmation response retried | The same redemption is returned (`replayed: true`); nothing is written twice | `qr-redemption`, live run |
| Transaction fails during confirmation | Full rollback: no redemption row, token `REVOKED` (DB) / `FAILED` (Redis), the code can't be retried | `security-and-fraud` |

## Geolocation: what it does and what it cannot do

The backend computes the haversine distance itself from the coordinates the phone reports and the branch coordinates in the database; it never trusts a client-side distance. For each fix it checks:

* the distance (≤ 200 m, with the measured distance returned);
* reported accuracy (> 0 and ≤ 100 m);
* fix age (≤ 60 s, not in the future);
* the OS mock-location flag;
* impossible travel against the last accepted fix (> 250 km/h).

Both the customer's phone (generation) and the scanner (scan) are checked. Moving a branch takes effect immediately. Edge cases are tested in `security-and-fraud.e2e-spec`:

* 199 m accepted and 201 m rejected;
* missing or invalid coordinates;
* 0 m or poor accuracy;
* stale and future timestamps;
* a moved branch.

**Limitations.** GPS checks reduce casual fraud; they are not proof of presence:

* Coordinates are self-reported. A rooted or jailbroken phone, an emulator, or a modified app can report any position, and can hide the mock flag.
* Accuracy is self-reported too. A plausible but false 10 m fix passes.
* Indoors and in dense city centres real accuracy can be poor, so honest users may be refused. The 100 m accuracy limit is a trade-off.
* The impossible-travel check only compares against the last fix this platform accepted.

**Why redemption still holds:** fraud requires both the customer's fresh, device-bound, single-use code **and** a cashier at the branch confirming it. The location checks add evidence and audit trails (`geo.suspicious_location`, `qr.*`), not certainty.

**Recommended next steps:** platform attestation (Play Integrity / App Attest) for the device binding, and anomaly review of the scan log and audit log.

## Audit findings (Prompt 6)

| # | Severity | Finding | Fix | Verified by |
| --- | --- | --- | --- | --- |
| 1 | Medium | `POST /qr/generate` without `location`, or `/partner/qr/scan` without `scannerLocation`, crashed with 500 (`@ValidateNested` lets `undefined` through) | `@IsDefined() @IsObject()` on both; the API now answers 400 `VALIDATION_FAILED` | `security-and-fraud.e2e-spec` |
| 2 | Low | `429` from the sign-in bucket carried `Retry-After-auth` instead of the standard `Retry-After` (named throttler), so clients could not back off correctly | The throttler guard always sets `Retry-After` | Guard unit test, smoke script |
| 3 | Low | Swagger was served by default even with `NODE_ENV=production` | Default is now off in production unless `SWAGGER_ENABLED=true` | Config unit test |
| 4 | Low | Confirming a code whose redemption transaction had failed returned a misleading `INVALID_VERIFICATION` | Returns `QR_FAILED` (as a scan does) | `security-and-fraud.e2e-spec` |
| 5 | Low (visibility) | The admin dashboard had no view of the audit trail (fraud signals, failed sign-ins) | New **Audit log** page (`audit-logs:read`) with fraud and sign-in presets | `AuditLogPage.test` |
| — | Fixed in Prompt 5 | Confirmation was not idempotent: a retried confirmation after a lost response failed | Same-staff replay returns the original redemption | `qr-redemption.e2e-spec`, live run |

**No critical authorization weakness was found.** The IDOR, RBAC and staff-scope tests above pass, and the live run confirmed cashiers can't read statistics or other branches.

## Residual risks and recommendations

* **Account enumeration:** registration answers `ACCOUNT_EXISTS` for a used email or phone. This is rate-limited and accepted for usability; sign-in and password reset don't reveal accounts.
* **Admin MFA:** not implemented. Recommended (TOTP or WebAuthn) for `SUPER_ADMIN` and `ADMIN`.
* **Secrets:** `.env` on the host. In production use a secret manager, rotate `JWT_ACCESS_SECRET` / `QR_TOKEN_SECRET` (all sessions and live codes are invalidated), and keep them different.
* **Device binding:** relies on a server-issued secret in the OS keystore, not hardware attestation (see above).
* **Notifications:** `NOTIFICATION_DELIVERY=log` is development only. Configure a real email/SMS provider before launch; codes are already redacted in storage.
* **Image URLs:** remote logo and menu image URLs are loaded by clients (third-party hosting can see client IPs). Proxy or self-host images if that matters.

## Running the security checks

```bash
cd apps/backend && npm run test:e2e                     # includes security-and-fraud.e2e-spec.ts
BASE_URL=http://localhost:8090 scripts/security-smoke.sh # headers, CORS, limits, errors (live server)
python3 scripts/audit-api-paths.py                      # every client call exists in the API
```
