# User app (subscribers)

Flutter 3.50 app for subscribers. It talks only to the real API (`/api/v1`). Subscribers can:

* sign up (personal or corporate with a company invitation);
* buy and manage a subscription;
* find restaurants nearby or on a map;
* pick a branch and an included menu;
* show a server-issued, 30-second QR code at the counter;
* see their lunch history.

**Stack:**
* **State, navigation, HTTP:** Riverpod 3, GoRouter 18 (bottom-navigation shell and redirects), Dio 5.
* **Models:** Freezed + json_serializable.
* **Device services:**
  * flutter_secure_storage for the session, device id and device secret.
  * geolocator for location.
  * Google Maps behind a `MapProvider` interface.
  * qr_flutter for the QR image.
  * url_launcher for hosted payment pages.
* **Localization:** gen-l10n (Azerbaijani default, English and Russian).

## Run

```bash
flutter pub get
cp config/dev.example.json config/dev.json
flutter run --dart-define-from-file=config/dev.json
```

`API_BASE_URL` depends on the target:

* Android emulator: `http://10.0.2.2:3000/api/v1`.
* iOS simulator: `http://localhost:3000/api/v1`.
* Docker Compose gateway: `http://localhost:8090/api/v1`.

| define | Default | Purpose |
| --- | --- | --- |
| `APP_ENV` | `development` | `production` requires an `https` API URL and disables sandbox payments |
| `API_BASE_URL` | `http://localhost:3000/api/v1` | Versioned API root |
| `PAYMENT_GATEWAY` | `hosted` | `hosted`: open the provider's checkout page returned by the API. `sandbox` (development only): the payment screen also shows **Approve / Decline** buttons. They ask the API's sandbox gateway to send its signed webhook |

Demo account (when the backend is seeded with `SEED_DEMO_DATA=true`): `user@example.com` / `SEED_DEMO_PASSWORD`. The demo restaurants are in Istanbul, so use a simulator location there. The demo menus are served Mon–Fri 11:30–15:00 local time.

### Platform setup

* **Location:**
  * Android: `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION`.
  * iOS: `NSLocationWhenInUseUsageDescription`.
  * Precise location is needed to generate a QR code.
* **Google Maps key (not committed):**
  * Android: `MAPS_API_KEY=...` in `android/local.properties` (or the environment).
  * iOS: `ios/Flutter/Secrets.xcconfig` with `MAPS_API_KEY = ...`.
* **Cleartext HTTP:**
  * Debug Android builds allow cleartext HTTP to a local backend only (`src/debug/AndroidManifest.xml`).
  * iOS allows local networking only.
* **Android release signing:** `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`).
* **Push notifications:** see [Push](#push-notifications).

## Features

| Area | What the user can do |
| --- | --- |
| Start | Splash (session restore), onboarding (first launch), sign-in with email or phone, registration, forgot/reset password, email and phone verification |
| Registration | **Personal (B2C):** name, phone (E.164), email, password (≥ 10 characters, letters and digits). **Corporate (B2B):** the same plus the 10-character invitation code the company sent to that email. A company can only be joined with a valid invitation for the same email; the API enforces this |
| After sign-in | Loads profile, devices and subscription status. Then home, or **device confirmation** if this installation isn't the account's bound device |
| Home | Current plan, expiry, remaining lunches (today, this month, total), today's availability, a prominent **Get lunch QR** action, recommended (in plan and serving now), nearby and recently visited restaurants |
| Restaurants | List and map views. Search by name. Area: near me with a radius, a city, or "search this area" on the map. Filters: in my plan, serving now. Sort by distance or name. Cards show logo, nearest branch, address, distance, lunch status and how many menus are in the plan. Infinite scroll |
| Restaurant → branch → menu | Branches by distance with lunch hours. Each branch's menus show image, description, items and regular price, labelled **Included in your plan**, **Upgrade required**, **Subscription required** or **Currently unavailable** (with the reason). Only a menu that is included *and* served now can be selected for a QR code. Menus outside the plan list the plans that include them |
| QR | Gets a precise location, asks the API for a token, shows the QR with a live countdown, follows the status until the cashier confirms. Specific messages for every location and eligibility failure, with the right action (open settings, choose a plan, confirm device, retry) |
| Subscription | Current and pending subscription, expired notice, plans with limits and menu counts, plan details (every included restaurant, branch and menu), side-by-side comparison, checkout with promo code, payment status, subscription history |
| History | Lunches with restaurant, branch, menu, date, time, status and reference. Filters by date range and restaurant. Pagination |
| Profile | Personal info (edit), verification status, account type, company and payment split (B2B) or join a company, subscription, devices (this one, revoke others), security (change password, confirm device again, location note), language (az / en / ru), sign out |

## Rules the app follows

* **QR codes:**
  * Every code comes from `POST /qr/generate` (signed, 30 s, single use, bound to the device). The app never builds a code itself.
  * The QR image contains only the opaque `qrPayload`, never a name, phone or other personal data.
  * An expired code is replaced automatically at most **2** times, then the user must tap **Generate a new code**, so an open screen can't create tokens indefinitely.
  * Only one generation request runs at a time.
  * A scanned code is never replaced.
* **Location:**
  * Before each QR request the app checks that location services are on, permission is granted, and the fix is fresh and precise (≤ 100 m accuracy, the server default).
  * It sends latitude, longitude, accuracy, timestamp and the platform's mock-location flag.
  * The API independently enforces the 200 m geofence, accuracy, freshness and plausibility.
  * GPS checks reduce fraud risk but are **not** absolute protection against spoofing; the app says so in Security settings.
* **One active device per account:**
  * Confirming this device needs the password. It revokes the previous device and signs out every other session.
  * The server returns a device secret once. It is kept in the Keychain or Keystore and sent as `X-Device-Secret` with QR requests.
  * If the account is confirmed on another phone, this one is signed out with an explanation.
* **Payments:**
  * A purchase is created on the server as `PENDING_PAYMENT` with an `Idempotency-Key`, so a retried tap returns the same purchase.
  * The app then opens the provider's hosted page (`checkoutUrl`) if there is one and polls `GET /payments/:id`.
  * Success is shown only after the API reports the payment as succeeded **and** `GET /subscriptions/me` returns the subscription as active.
  * The subscription is activated by the provider's verified webhook on the server, never by a client-side signal.
  * Pending purchases can be cancelled.
* **Tokens:**
  * The access and refresh tokens live in secure storage.
  * Concurrent `401`s share one refresh, because refresh tokens are single use.
  * A revoked or expired session returns to sign-in with the reason.

### Payment gateway

`PaymentGateway` is the app-side port.

* `HostedCheckoutGateway` opens the `https` checkout URL returned by the API in the browser and reports nothing as paid.
* An Azerbaijan-compatible acquirer is added on the **backend** as a new `PaymentProvider` that returns a hosted `checkoutUrl` and verifies its webhooks. The app needs no change.
* A provider SDK that must run in-app would be a new `PaymentGateway` implementation selected in `core/providers.dart`.

### Push notifications

`PushMessaging` is an interface. The default `DisabledPushMessaging` returns no token, and the in-app notification inbox is used instead. To enable Firebase Cloud Messaging:

1. Add `firebase_core` and `firebase_messaging`.
2. Add the platform files (`google-services.json`, `GoogleService-Info.plist`).
3. Implement `FcmPushMessaging` and override `pushMessagingProvider`.

The token is then sent automatically as `pushToken` when the device is confirmed.

### Errors

`core/errors/error_messages.dart` maps every backend error code and every network and location failure to a localized message and a recovery action:

* HTTP 401, 403, 404, 409, 422 and 429, 5xx, timeouts and no connection;
* the `LOCATION_*` codes, `MENU_NOT_IN_PLAN`, `NO_ACTIVE_SUBSCRIPTION`, daily, monthly and total limits, `QR_EXPIRED`, `DEVICE_NOT_VERIFIED`, `PROMO_*`, and the others.

Raw server text is never shown. Screens have loading, empty, error (with retry) and offline states.

## Localization

* ARB files are in `lib/l10n/`. `app_az.arb` is the template and default locale; `app_en.arb` and `app_ru.arb` are complete.
* The three files are generated from one table in `tool/gen_arb.py`, so a key can't be missing in one language:

  ```bash
  python3 tool/gen_arb.py && flutter gen-l10n
  ```

* Material strings come from `material_ui` (Flutter 3.50 moved Material into its own package) and Cupertino strings from `cupertino_ui`. Both support Azerbaijani.
* The language can be changed in Profile and is remembered.

## Structure

```
lib/
  app/                  MaterialApp.router (locales, theme), GoRouter (shell + redirects), theme
  core/
    config/             AppConfig (dart-define, validated)
    network/            ApiClient (bearer, X-Device-Id, X-Device-Secret on demand, single-flight refresh,
                        envelope unwrap), ApiException
    errors/             backend code → localized message + action
    storage/            KeyValueStore (secure / in-memory), TokenStorage, DeviceCredentials
    device/             DeviceIdentity (installation UUID), DeviceDescriber (platform/model)
    location/           LocationService (permission, GPS, accuracy, freshness, mock flag)
    maps/               MapProvider interface, GoogleMapProvider (camera bounds for "search this area")
    payments/           PaymentGateway port, HostedCheckoutGateway
    push/               PushMessaging port (FCM-ready), DisabledPushMessaging
    l10n/               context.l10n, formatting helpers, LocaleController, OnboardingController
    models/, utils/, widgets/   paging, formatting, validators, state views, shared UI
    providers.dart      root providers (overridden in tests)
  features/<feature>/{data,application,presentation}
    auth/               models, repository, SessionController, sign-in/up, reset, verify, device confirmation
    home/               home providers and screen
    discovery/          restaurant search, filters, list/map, restaurant, branch and menu screens
    qr/                 QrController (countdown, capped refresh, status polling), QR screen
    subscriptions/      plans, compare, checkout, PaymentStatusController, payment status, history
    history/            redemption history with filters and paging
    profile/            profile, edit, devices, security
  l10n/                 ARB files + generated AppLocalizations
```

## Code generation

```bash
dart run build_runner build --delete-conflicting-outputs   # Freezed / json_serializable (*.freezed.dart, *.g.dart)
flutter gen-l10n                                           # also runs on flutter pub get / build
```

Generated files are committed, so the app builds without running these.

## Tests

```bash
flutter analyze
flutter test        # 80 tests
```

The tests run the real repositories and `ApiClient` against an in-memory fake of the HTTP API (`test/support/fake_backend.dart`), with JSON fixtures shaped like the real responses. Location, maps, payments and the clock are faked. Coverage:

| Area | Tests |
| --- | --- |
| API client | Envelope, headers, device proof, error mapping, offline, single-flight refresh, session end, revoked session |
| Errors | Azerbaijani messages, status fallbacks, distance in "too far", location actions, English |
| Routing | Splash, onboarding, sign-in, device confirmation, home redirects; discovery query building |
| Registration and login | B2C and B2B (invitation required), validation, invalid invitation, wrong password, device binding, revoked-session notice |
| Navigation | Onboarding, all five tabs, device re-binding, offline start, logout |
| Discovery | List contents, search and filters sent to the API, empty state, map markers and "search this area", error and retry |
| Branch and menu | Eligibility labels, only redeemable menus selectable, QR request uses the chosen branch and menu, upgrade plans for a menu outside the plan |
| QR | Request with location and device proof, countdown, capped auto-refresh, concurrency guard, redemption confirmation, scanned codes not replaced, location and server refusals; screen states for permission, GPS off, too far, not in plan, expired subscription, daily limit |
| Subscriptions | Home status, no subscription, daily limit used, expired notice, pending purchase, plan details, comparison |
| Promo code and checkout | Valid and invalid promo codes, purchase with an idempotency key leading to payment status, purchase errors |
| Payment status | Pending → succeeded only once the subscription is active on the server, failed, cancel pending purchase, sandbox approval |
| History | Contents, pagination, restaurant filter, date filter, empty state |

> **Known Flutter tool issue:** `flutter test` crashes while copying native assets when the project
> path contains parentheses (as in `Documents - MacBook Pro (6)`). Flutter's `otool` output parser
> doesn't handle them. Run the tests from a path without parentheses, e.g. clone or copy the repo to
> `~/dev/business-lunch-platform`. `flutter analyze` and builds are not affected.
