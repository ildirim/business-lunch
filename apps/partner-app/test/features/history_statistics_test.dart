import 'package:business_lunch_partner/l10n/generated/app_localizations_az.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  final l = AppLocalizationsAz();

  Future<TestEnv> open(WidgetTester tester, String tab, {void Function(TestEnv env)? stubs, String role = 'MANAGER'}) async {
    final env = TestEnv();
    await env.seed(signedIn: true, role: role);
    env.stubDashboard();
    stubs?.call(env);
    await env.pump(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
    await settle(tester);
    return env;
  }

  Map<String, dynamic> lastHistoryQuery(TestEnv env) => env.backend.calls('GET', '/partner/redemptions').last.queryParameters;

  group('redemption history', () {
    testWidgets('shows date, time, customer reference, menu, status, staff and payout', (tester) async {
      await open(
        tester,
        l.navHistory,
        stubs: (env) => env.backend.reply('GET', '/partner/redemptions', Fx.page([Fx.redemption(), Fx.redemption(id: 'x2', status: 'CANCELLED')])),
      );
      expect(find.text('Aysel M.'), findsNWidgets(2));
      expect(find.text('BL-x2'), findsOneWidget);
      expect(find.text(l.historyStaff('Elvin Quliyev')), findsNWidgets(2));
      expect(find.text(l.historyPayout('9.50 ₼')), findsNWidgets(2));
      expect(find.text(l.historyCancelled), findsOneWidget);
    });

    testWidgets('period, menu and status filters are sent to the API', (tester) async {
      final env = await open(tester, l.navHistory);
      expect(lastHistoryQuery(env)['branchId'], 'b1');
      await tester.tap(find.byKey(const Key('period.last7')));
      await settle(tester);
      final q = lastHistoryQuery(env);
      expect(DateTime.parse(q['to'] as String).difference(DateTime.parse(q['from'] as String)).inDays, 6);

      await tester.tap(find.byKey(const Key('filter.menu')));
      await settle(tester);
      await tester.tap(find.text('Biznes nahar').last);
      await settle(tester);
      expect(lastHistoryQuery(env)['lunchMenuId'], 'm1');

      await tester.tap(find.byKey(const Key('filter.status')));
      await settle(tester);
      await tester.tap(find.text(l.historyCancelled).last);
      await settle(tester);
      expect(lastHistoryQuery(env)['status'], 'CANCELLED');
      expect(lastHistoryQuery(env)['lunchMenuId'], 'm1');
    });

    testWidgets('paginates', (tester) async {
      final env = await open(
        tester,
        l.navHistory,
        stubs: (env) => env.backend.on('GET', '/partner/redemptions', (r) {
          if (r.queryParameters['pageSize'] != 20) return ok(Fx.page([Fx.redemption()]));
          final page = r.queryParameters['page'] as int;
          return ok(Fx.page([Fx.redemption(id: 'p$page')], page: page, totalPages: 2, total: 2));
        }),
      );
      expect(find.text('BL-p1'), findsOneWidget);
      await tester.tap(find.byKey(const Key('history.more')));
      await settle(tester);
      expect(find.text('BL-p2'), findsOneWidget);
      expect(env.backend.calls('GET', '/partner/redemptions').where((r) => r.queryParameters['page'] == 2), hasLength(1));
    });

    testWidgets('empty period', (tester) async {
      await open(tester, l.navHistory, stubs: (env) => env.backend.reply('GET', '/partner/redemptions', Fx.page(const [])));
      expect(find.text(l.historyEmpty), findsOneWidget);
    });
  });

  group('statistics', () {
    testWidgets('daily, weekly and monthly totals, payout, chart, popular menus and failures from the API', (tester) async {
      final env = await open(
        tester,
        l.navStatistics,
        stubs: (env) {
          env.backend.on('GET', '/partner/statistics', (r) {
            final q = r.queryParameters;
            final days = DateTime.parse(q['to'] as String).difference(DateTime.parse(q['from'] as String)).inDays;
            final today = DateTime.now();
            final iso = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
            return ok(switch (days) {
              0 => Fx.statistics(completed: 5, payout: '47.5'),
              6 => Fx.statistics(completed: 31, payout: '294.5'),
              29 => Fx.statistics(
                completed: 90,
                byDay: [
                  {'date': iso, 'count': 5},
                ],
              ),
              _ => Fx.statistics(
                completed: 60,
                payout: '570',
                topMenus: [
                  {'lunchMenuId': 'm1', 'name': 'Biznes nahar', 'count': 40},
                  {'lunchMenuId': 'm2', 'name': 'Vegan nahar', 'count': 20},
                ],
              ),
            });
          });
        },
      );
      expect(find.text('5'), findsWidgets);
      expect(find.text('47.50 ₼'), findsOneWidget);
      expect(find.text('31'), findsOneWidget);
      expect(find.text('294.50 ₼'), findsOneWidget);
      expect(find.text('60'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Vegan nahar'), 200, scrollable: find.byType(Scrollable).last);
      expect(find.text('Biznes nahar'), findsOneWidget);
      await tester.scrollUntilVisible(find.text(l.errQR_EXPIRED), 200, scrollable: find.byType(Scrollable).last);
      expect(find.text('${l.statsFailed}: 4'), findsOneWidget);
      expect(env.backend.calls('GET', '/partner/statistics').every((r) => r.queryParameters['branchId'] == 'b1'), isTrue);
    });

    testWidgets('statistics errors offer a retry', (tester) async {
      await open(tester, l.navStatistics, stubs: (env) => env.backend.error('GET', '/partner/statistics', 500, 'INTERNAL_ERROR'));
      expect(find.text(l.errServer), findsWidgets);
    });
  });
}
