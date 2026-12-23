import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:user_app/app.dart';
import 'package:user_app/core/bootstrap.dart';
import 'package:user_app/core/session.dart';

import 'fake_api.dart';

final _menu = {
  'id': 'm1',
  'name': 'Daily lunch',
  'items': [
    {'name': 'Soup'},
  ],
  'availableFrom': '12:00',
  'availableUntil': '15:00',
  'branch': {
    'name': 'Centre',
    'address': '1 Main St',
    'city': 'Town',
    'latitude': '40.4093',
    'longitude': '49.8671',
    'restaurant': {'name': 'Bistro'},
  },
};

void main() {
  var qrStatus = 'ISSUED';

  Future<FakeAdapter> start(WidgetTester tester, {String? refreshToken, Reply? login}) async {
    qrStatus = 'ISSUED';
    final tokens = ok({'accessToken': 'a', 'refreshToken': 'r'});
    final adapter = FakeAdapter(
      (request) => switch (request.path) {
        '/auth/user/refresh' => tokens,
        '/auth/user/login' => login ?? tokens,
        '/auth/me' => ok({'id': '1', 'fullName': 'Alex', 'email': 'alex@example.com'}),
        '/user/subscription' => ok({
          'plan': {'name': 'Basic'},
          'endsAt': '2030-01-01T00:00:00Z',
          'maxLunchesDaily': 1,
          'maxLunchesTotal': 20,
          'redeemedToday': 0,
          'redeemedTotal': 3,
        }),
        '/user/menus' => ok([_menu]),
        '/user/qr-tokens' => ok({
          'id': 'q1',
          'token': 'BL1.abc',
          'ttlSeconds': 90,
          'menu': {'name': 'Daily lunch'},
          'branch': {'name': 'Centre'},
        }),
        '/user/qr-tokens/q1' => ok({'status': qrStatus}),
        _ => refuse(404, 'NOT_FOUND'),
      },
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: retryUnlessRefused,
        overrides: [
          apiClientProvider.overrideWithValue(
            fakeClient(adapter, MemorySessionStore(refreshToken)),
          ),
        ],
        child: const UserApp(),
      ),
    );
    await tester.pumpAndSettle();
    return adapter;
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'alex@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'correct horse');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
  }

  testWidgets('signs in with the device id and shows the menus', (tester) async {
    final adapter = await start(tester);
    expect(find.text('Sign in'), findsOneWidget);
    await signIn(tester);

    final body = adapter.to('/auth/user/login').single.data as Map;
    expect(body['deviceId'], 'test-device-0000001');
    expect(find.text('Daily lunch'), findsOneWidget);
    expect(find.textContaining('17 lunches left'), findsOneWidget);
  });

  testWidgets('stays on the login screen and explains a refusal', (tester) async {
    await start(tester, login: refuse(403, 'DEVICE_CHANGE_COOLDOWN'));
    await signIn(tester);
    expect(find.text('message of DEVICE_CHANGE_COOLDOWN'), findsOneWidget);
  });

  testWidgets('shows a QR code and notices when it is scanned', (tester) async {
    await start(tester, refreshToken: 'r');
    await tester.tap(find.text('Get lunch'));
    // The countdown never settles, so advance step by step.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(QrImageView), findsOneWidget);

    qrStatus = 'USED';
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.text('Enjoy your lunch!'), findsOneWidget);
  });
}
