# Partner app (restaurant staff)

Flutter 3.50 app for restaurant owners, managers and cashiers. Staff use it to verify subscribers' lunch QR codes and record redemptions at their branch. It talks only to the real API (`/partner/*`, `/notifications/me`). Every check happens on the server.

**Stack:**
* **State, navigation, HTTP:** Riverpod 3, GoRouter 18 (shell with a central Scan button and redirects), Dio 5.
* **Models:** Freezed + json_serializable.
* **Device services:**
  * flutter_secure_storage for the session, device id and chosen branch.
  * mobile_scanner for the camera.
  * geolocator for the scanner's location.
* **Localization:** gen-l10n (Azerbaijani default, English and Russian).

## Run

```bash
flutter pub get
cp config/dev.example.json config/dev.json   # API_BASE_URL: http://10.0.2.2:3000/api/v1 (Android emulator)
flutter run --dart-define-from-file=config/dev.json
```

| define | Default | Purpose |
| --- | --- | --- |
| `APP_ENV` | `development` | `production` requires an `https` API URL |
| `API_BASE_URL` | `http://localhost:3000/api/v1` | Versioned API root |

Demo staff accounts (backend seeded with `SEED_DEMO_DATA=true`), password `SEED_DEMO_PASSWORD`:

* `cashier@greenfork.example` (cashier);
* `manager@harborgrill.example` (manager).

Permissions:

* **Android:** camera, fine/coarse location, vibration.
* **iOS:** `NSCameraUsageDescription`, `NSLocationWhenInUseUsageDescription`.
* Debug Android builds allow cleartext HTTP to a local backend only.

## Features

| Area | What staff can do |
| --- | --- |
| Sign-in | Phone or email and password, forgot/reset password. The session is bound to this device (`deviceId` at sign-in, `X-Device-Id` on every request). The API accepts scans only from that device |
| Branch | After sign-in the app loads the profile, restaurant and the branches the API lists as assigned. One branch is selected automatically; with several, staff pick one. The API confirms access (`GET /partner/branches/:id`) before the branch becomes active. The choice is remembered per staff member, and dropped if the branch is no longer assigned |
| Dashboard | Restaurant, active branch and a large **Scan** action. Today's lunches served, successful scans, failed scans, codes awaiting confirmation, estimated payout (owners and managers) and recent redemptions. All figures come from the API |
| Scanner | Full-screen camera with a large scan window and guidance. The flow: scan → location → **server verification** → summary → **Confirm lunch** → **server redemption** → **Next customer**. Vibration and sound mark success and failure |
| Verification result | Success: green check, customer (masked name), plan, restaurant, branch, menu and its items, lunches left today, and a countdown of the confirmation window. Failure: a clear reason (expired, already used, being redeemed elsewhere, invalid, subscription inactive, menu not in plan, wrong branch, outside the geofence, limit reached, lunch unavailable, no permission) |
| Branches | Authorized branches, address, phone, opening hours and lunch window. Owners and managers can pause or resume lunch service (`branches:operate`). While paused, no code is accepted there |
| Menus | The active branch's menus with items, serving days and hours, and live availability with reasons. Read-only: prices, payouts and plan eligibility are managed by administrators |
| History | Date, time, customer reference, menu, status, staff member and payout. Filters: today, yesterday, last 7 days, last 30 days, a custom range, menu and status. Infinite scroll |
| Statistics (owners and managers) | Lunches and payout for today, the last 7 days and this month. A 30-day daily chart, the most popular menus, and failed verifications by reason |
| Staff (owners and managers) | Read-only directory: profile, role, assigned branches, status and last sign-in. Owners see the restaurant, managers see their branches. Account changes are an administrator task |
| Notifications | In-app inbox: platform announcements, branch status changes (e.g. lunch service paused by a colleague), menu availability changes, operational messages. Push is prepared behind `PushMessaging` (see the user app README for enabling FCM) |
| Profile | Name, role, restaurant, language (az / en / ru), sign-out |

## Security model

The app never decides that a code is valid. It relays the scanned text, the active branch and the device's location to the API.

* **Server-side checks:**
  * signature and 30-second expiry;
  * single use;
  * the customer's subscription and plan;
  * the branch and the staff member's authorization;
  * both geofences (the customer's phone and the scanner);
  * daily, monthly and total limits;
  * lunch availability.
* **Local precheck:** the app only rejects text that is not a Business Lunch code at all, so another app's QR is never sent.
* **Two steps:**
  * `scan` holds the code for this staff member (a short verification window).
  * `confirm` redeems it in one database transaction with a row lock.
  * Two devices scanning or confirming the same code: exactly one succeeds. The others get `QR_ALREADY_SCANNED` or `QR_ALREADY_USED`.
* **Idempotent confirmation:**
  * If the network drops during confirmation, the app retries with the **same** `verificationId`.
  * The API returns the original redemption (`replayed: true`) instead of creating a second one.
  * The server's answers (e.g. `QR_ALREADY_USED`) are never retried.
* **Loading lock:** while a code is being handled the camera ignores further detections, and the same code isn't resubmitted for a few seconds after a result. **Confirm** can't be submitted twice.
* **Audit:**
  * The API logs every scan and confirmation attempt.
  * It flags bursts of rejected scans as suspicious and audits forged and wrong-branch codes.
* **Branch scope:**
  * The API scopes every partner call to the staff member's restaurant and assigned branches.
  * A branch that is no longer authorized makes the app re-read the assignment.
* **Role gating:**
  * Role-specific screens (statistics, staff, lunch-service switch) only appear when the profile's permissions include them.
  * The API enforces the same permissions.

## Errors

`core/errors/error_messages.dart` maps every backend code, network failure (timeout, no connection) and location failure to an Azerbaijani message (English and Russian prepared) with a recovery action. Server text and stack traces are never shown. Camera permission problems show an explanation with a link to settings.

## Structure

```
lib/
  app/              MaterialApp.router, GoRouter (session redirects, shell + Scan FAB), theme
  core/             config, ApiClient (single-flight refresh via /partner/auth/refresh), errors, storage,
                    device id, location, scan feedback (haptics/sound), push port, l10n, widgets (bar charts)
  features/
    auth/           models, repository, SessionController (profile, branches, active branch), sign-in, reset
    branches/       branch selection, branches, branch detail (lunch switch), menus
    scanner/        QR precheck, ScanRepository, ScannerController (state machine), camera port, scanner screen
    dashboard/      today's figures and recent activity
    history/        filters, paging, redemption tiles
    statistics/     overview (today / 7 days / month), charts
    staff/          read-only directory
    notifications/  inbox
    settings/       More: navigation, language, sign-out
  l10n/             ARB files (generated by tool/gen_arb.py) + generated AppLocalizations
```

Code generation:

```bash
dart run build_runner build --delete-conflicting-outputs
python3 tool/gen_arb.py && flutter gen-l10n
```

Generated files are committed.

## Tests

```bash
flutter analyze
flutter test        # 64 tests
```

The tests run the real repositories and `ApiClient` against an in-memory HTTP fake with API-shaped fixtures. The camera, location, haptics and clock are faked.

| Area | Tests |
| --- | --- |
| Authentication | Sign-in with this device id, wrong credentials, session expiry, logout, refresh single-flight |
| Branch selection | Automatic single branch, choosing among several (confirmed by the API), a refused branch, a saved branch no longer assigned, no branches |
| Staff authorization | Cashier: no payout, statistics, staff or lunch switch. Manager: staff directory and lunch switch. A server refusal is shown |
| QR scanning | Request contents (raw code, branch, location, device), the verified summary, guidance, non-platform codes, location failures |
| Rejections | Expired, duplicate (already used / being scanned), wrong branch, invalid, subscription, plan, geofence, limit, availability, permission. An unauthorized branch reloads the assignment |
| Confirmation | Success, a single request on repeated taps, idempotent retry after a network loss (same verification), a final failure when another device redeemed, the confirmation window expiring |
| Concurrent scans | Detections ignored while busy, no immediate resubmission of the same code |
| History | Contents, period/menu/status filters, pagination, empty state |
| Statistics | Today/7-day/month figures, chart, popular menus, failure reasons, errors |
| Dashboard, menus | API figures for today and the active branch, read-only menus with availability |

> **Known Flutter tool issue:** `flutter test` crashes when the project path contains parentheses
> (as in `Documents - MacBook Pro (6)`). Run the tests from a path without parentheses.
> `flutter analyze` and builds are not affected.
