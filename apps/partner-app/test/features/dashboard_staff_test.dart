import 'package:business_lunch_partner/l10n/generated/app_localizations_az.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  final l = AppLocalizationsAz();

  Future<TestEnv> open(WidgetTester tester, {String role = 'MANAGER', void Function(TestEnv env)? stubs}) async {
    final env = TestEnv();
    await env.seed(signedIn: true, role: role);
    env.stubDashboard();
    stubs?.call(env);
    await env.pump(tester);
    return env;
  }

  Future<void> tab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await settle(tester);
  }

  String metric(WidgetTester tester, String key) =>
      tester.widgetList<Text>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text))).map((t) => t.data).join('|');

  testWidgets('dashboard: every figure comes from the API for today and the active branch', (tester) async {
    final env = await open(tester);
    expect(metric(tester, 'metric.redemptions'), contains('12'));
    expect(metric(tester, 'metric.success'), contains('14'));
    expect(metric(tester, 'metric.failed'), contains('4'));
    expect(metric(tester, 'metric.pending'), contains('2'));
    expect(find.text('114.00 ₼'), findsOneWidget);
    expect(find.text('BL-x1'), findsOneWidget);
    final activity = env.backend.calls('GET', '/partner/qr/activity').single.queryParameters;
    final today = DateTime.now();
    final iso = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    expect(activity, {'branchId': 'b1', 'from': iso, 'to': iso});
  });

  group('staff authorization', () {
    testWidgets('a cashier sees no payout, no statistics and no staff management', (tester) async {
      final env = await open(tester, role: 'CASHIER');
      expect(find.text(l.homePayout), findsNothing);
      expect(env.backend.calls('GET', '/partner/statistics'), isEmpty);
      await tab(tester, l.navStatistics);
      expect(find.text(l.statsRestricted), findsOneWidget);
      await tab(tester, l.navMore);
      expect(find.byKey(const Key('more.staff')), findsNothing);
      await tester.tap(find.text(l.branchesTitle));
      await settle(tester);
      await tester.tap(find.text('Nizami filialı').last);
      await settle(tester);
      expect(find.byKey(const Key('branch.lunchToggle')), findsNothing);
    });

    testWidgets('a manager can view staff (read-only) and pause lunch service', (tester) async {
      final env = await open(
        tester,
        stubs: (env) {
          env.backend.reply('GET', '/partner/staff', Fx.page([Fx.staffMember(), Fx.staffMember(id: 's3', name: 'Rauf Həsənov', role: 'MANAGER')]));
          env.backend.on('PATCH', '/partner/branches/b1/lunch-availability', (r) {
            expect(r.data, {'isLunchAvailable': false});
            return ok(Fx.branch(lunch: false));
          });
        },
      );
      await tab(tester, l.navMore);
      await tester.tap(find.byKey(const Key('more.staff')));
      await settle(tester);
      expect(find.text('Nigar Əliyeva'), findsOneWidget);
      expect(find.text(l.staffReadOnlyNote), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await settle(tester);

      await tester.tap(find.text(l.branchesTitle));
      await settle(tester);
      await tester.tap(find.text('Nizami filialı').last);
      await settle(tester);
      await tester.tap(find.byKey(const Key('branch.lunchToggle')));
      await settle(tester);
      await tester.tap(find.text(l.commonConfirm));
      await settle(tester);
      expect(env.backend.calls('PATCH', '/partner/branches/b1/lunch-availability'), hasLength(1));
    });

    testWidgets('the server still decides: a refused action shows the permission message', (tester) async {
      await open(tester, stubs: (env) => env.backend.error('PATCH', '/partner/branches/b1/lunch-availability', 403, 'MISSING_PERMISSION'));
      await tab(tester, l.navMore);
      await tester.tap(find.text(l.branchesTitle));
      await settle(tester);
      await tester.tap(find.text('Nizami filialı').last);
      await settle(tester);
      await tester.tap(find.byKey(const Key('branch.lunchToggle')));
      await settle(tester);
      await tester.tap(find.text(l.commonConfirm));
      await settle(tester);
      expect(find.text(l.errMISSING_PERMISSION), findsOneWidget);
    });
  });

  testWidgets('menus are read-only with live availability', (tester) async {
    await open(
      tester,
      stubs: (env) => env.backend.reply('GET', '/partner/branches/b1/menus', [Fx.menu(), Fx.menu(id: 'm2', name: 'Vegan nahar', available: false)]),
    );
    await tab(tester, l.navMore);
    await tester.tap(find.text(l.menusTitle));
    await settle(tester);
    expect(find.text(l.menuReadOnlyNote), findsOneWidget);
    expect(find.text(l.menuAvailableNow), findsOneWidget);
    expect(find.text(l.menuNotAvailable), findsOneWidget);
    expect(find.text('• ${l.reasonOUTSIDE_SERVING_HOURS}'), findsOneWidget);
    expect(find.text('• Toyuq plov'), findsNWidgets(2));
  });
}
