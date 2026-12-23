import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:partner_app/app.dart';
import 'package:partner_app/core/bootstrap.dart';
import 'package:partner_app/core/session.dart';
import 'package:partner_app/features/scan/code_scanner.dart';

import 'fake_api.dart';

const _code = 'BL1.abc';

void main() {
  late void Function(String) scan;

  Future<FakeAdapter> start(
    WidgetTester tester, {
    required Reply redeem,
    List<String> permissions = const ['lunches:redeem', 'lunches:read'],
  }) async {
    final adapter = FakeAdapter(
      (request) => switch (request.path) {
        '/auth/partner/refresh' ||
        '/auth/partner/login' => ok({'accessToken': 'a', 'refreshToken': 'r'}),
        '/auth/me' => ok({
          'id': '1',
          'fullName': 'Sam',
          'restaurant': {'name': 'Bistro'},
          'branch': null,
          'permissions': permissions,
        }),
        '/partner/redemptions' => redeem,
        _ => refuse(404, 'NOT_FOUND'),
      },
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: retryUnlessRefused,
        overrides: [
          apiClientProvider.overrideWithValue(fakeClient(adapter, MemorySessionStore('r'))),
          scannerBuilderProvider.overrideWithValue((onCode) {
            scan = onCode;
            return const Text('camera');
          }),
        ],
        child: const PartnerApp(),
      ),
    );
    await tester.pumpAndSettle();
    return adapter;
  }

  final served = ok({
    'user': {'fullName': 'Alex Guest'},
    'menu': {
      'name': 'Daily lunch',
      'items': [
        {'name': 'Soup'},
      ],
    },
  });

  testWidgets('redeems a scanned code once and shows what to serve', (tester) async {
    final adapter = await start(tester, redeem: served);
    // The camera reports one code several times.
    scan(_code);
    scan(_code);
    await tester.pumpAndSettle();
    expect(find.text('Serve: Daily lunch'), findsOneWidget);
    expect(find.text('Guest: Alex Guest'), findsOneWidget);
    expect(adapter.to('/partner/redemptions'), hasLength(1));

    await tester.tap(find.text('Scan next'));
    await tester.pumpAndSettle();
    expect(find.text('camera'), findsOneWidget);
  });

  testWidgets('says clearly when a code must not be served', (tester) async {
    await start(tester, redeem: refuse(422, 'QR_EXPIRED'));
    scan(_code);
    await tester.pumpAndSettle();
    expect(find.text('Do not serve'), findsOneWidget);
    expect(find.text('message of QR_EXPIRED'), findsOneWidget);
  });

  testWidgets('does not send foreign QR codes to the server', (tester) async {
    final adapter = await start(tester, redeem: served);
    scan('https://example.com');
    await tester.pumpAndSettle();
    expect(find.text('Do not serve'), findsOneWidget);
    expect(adapter.to('/partner/redemptions'), isEmpty);
  });

  testWidgets('shows payouts to managers only', (tester) async {
    await start(tester, redeem: served);
    expect(find.text('Payouts'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await start(tester, redeem: served, permissions: ['payouts:read']);
    expect(find.text('Payouts'), findsOneWidget);
  });
}
