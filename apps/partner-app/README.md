# Partner app

For restaurant staff: scan lunch codes, see what to serve, history, menus, and payouts for managers. Staff accounts are created in the dashboard.

Flutter 3.50, Riverpod, Dio, GoRouter, secure storage. Android and iOS.

```bash
flutter pub get
flutter run --dart-define-from-file=config/dev.json
flutter analyze && flutter test
```

`config/dev.json` points at port 3000 of the computer, as an Android emulator sees it. For the iOS simulator
use `http://localhost:3000`, for a real phone the computer's network address. When the system runs in
Docker, use port 8080. Plain HTTP works in debug builds only: a release build refuses an address that is
not https.

| Folder | Contents |
| --- | --- |
| `lib/core` | API client, session, secure storage, router, shared widgets |
| `lib/features` | `auth`, `scan`, `history`, `menus`, `settlements` |

## Release

Create `config/prod.json` with the public address: `{ "API_BASE_URL": "https://api.example.com" }`.

For Android, create `android/key.properties` (ignored by git) with `storeFile`, `storePassword`, `keyAlias`
and `keyPassword`. Without it the build is unsigned.

```bash
flutter build appbundle --dart-define-from-file=config/prod.json
flutter build ipa --dart-define-from-file=config/prod.json    # on a Mac, with your Apple team
```
