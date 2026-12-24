import 'package:business_lunch_user/features/history/application/history_providers.dart';
import 'package:business_lunch_user/l10n/generated/app_localizations_az.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  final l = AppLocalizationsAz();

  Future<TestEnv> openHistory(WidgetTester tester, void Function(TestEnv) stubs) async {
    final env = TestEnv();
    await env.seed(signedIn: true, deviceBound: true);
    env.stubHome();
    stubs(env);
    await env.pump(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(l.navHistory)));
    await settle(tester);
    return env;
  }

  testWidgets('shows restaurant, branch, menu, date, time and status', (tester) async {
    await openHistory(
      tester,
      (env) => env.backend.reply(
        'GET',
        '/users/me/redemptions',
        Fx.page([Fx.redemption(), Fx.redemption(id: 'x2', restaurant: 'Harbor Grill', date: '2027-03-09')]),
      ),
    );
    expect(find.text('Harbor Grill'), findsOneWidget);
    expect(find.text('Nizami filialı'), findsNWidgets(2));
    expect(find.text('Biznes nahar'), findsNWidgets(2));
    expect(find.textContaining('10.03.2027'), findsOneWidget);
    expect(find.textContaining('09.03.2027'), findsOneWidget);
    expect(find.text(l.historyCompleted), findsNWidgets(2));
    expect(find.text(l.historyReference('BL-x1')), findsOneWidget);
  });

  testWidgets('loads further pages on demand', (tester) async {
    final env = await openHistory(tester, (env) {
      env.backend.on('GET', '/users/me/redemptions', (r) {
        final page = int.parse('${r.queryParameters['page']}');
        return ok(
          Fx.page(
            [Fx.redemption(id: 'p$page', restaurant: 'Restaurant $page')],
            page: page,
            totalPages: 2,
            total: 2,
          ),
        );
      });
    });
    expect(find.text('Restaurant 1'), findsOneWidget);
    await tester.tap(find.byKey(const Key('history.more')));
    await settle(tester);
    expect(find.text('Restaurant 2'), findsOneWidget);
    final pages = env.backend.calls('GET', '/users/me/redemptions').map((r) => r.queryParameters['page']).toList();
    expect(pages, containsAllInOrder([1, 2]));
    expect(find.byKey(const Key('history.more')), findsNothing);
  });

  testWidgets('filters by restaurant', (tester) async {
    final env = await openHistory(tester, (env) {
      env.backend.reply(
        'GET',
        '/restaurants',
        Fx.page(
          [Fx.restaurant(), Fx.restaurant(id: 'r2', name: 'Harbor Grill')],
          extra: {'context': Fx.context()},
        ),
      );
      env.backend.on(
        'GET',
        '/users/me/redemptions',
        (r) => ok(Fx.page(r.queryParameters['restaurantId'] == 'r2' ? [Fx.redemption(restaurant: 'Harbor Grill')] : [Fx.redemption()])),
      );
    });
    await tester.tap(find.byKey(const Key('history.restaurant')));
    await settle(tester);
    await tester.tap(find.text('Harbor Grill').last);
    await settle(tester);
    expect(env.backend.calls('GET', '/users/me/redemptions').last.queryParameters['restaurantId'], 'r2');
    expect(find.text('Harbor Grill'), findsWidgets);
  });

  test('filters by date range (sent as calendar dates)', () async {
    final env = TestEnv();
    await env.seed(signedIn: true, deviceBound: true);
    env.backend.reply('GET', '/users/me/redemptions', Fx.page([Fx.redemption()]));
    final c = env.container();
    addTearDown(c.dispose);
    final sub = c.listen(historyProvider, (_, _) {});
    addTearDown(sub.close);
    await c.read(historyProvider.future);
    c.read(historyFiltersProvider.notifier).setDates(DateTime(2027, 3, 1), DateTime(2027, 3, 9));
    await c.read(historyProvider.future);
    final q = env.backend.calls('GET', '/users/me/redemptions').last.queryParameters;
    expect(q['from'], '2027-03-01');
    expect(q['to'], '2027-03-09');
    expect(q['page'], 1);
  });

  testWidgets('empty history', (tester) async {
    await openHistory(tester, (env) => env.backend.reply('GET', '/users/me/redemptions', Fx.page(const [])));
    expect(find.text(l.historyEmpty), findsOneWidget);
  });
}
