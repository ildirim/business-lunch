import 'dart:async';

import 'package:business_lunch_user/features/qr/presentation/qr_screen.dart';
import 'package:business_lunch_user/l10n/generated/app_localizations_az.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  final l = AppLocalizationsAz();

  Future<TestEnv> signedIn(WidgetTester tester, {void Function(TestEnv)? stubs}) async {
    final env = TestEnv();
    await env.seed(signedIn: true, deviceBound: true);
    env.stubHome();
    stubs?.call(env);
    await env.pump(tester);
    return env;
  }

  Future<void> openTab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await settle(tester);
  }

  group('discovery', () {
    testWidgets('lists restaurants near the user with distance, branch and menus in plan', (tester) async {
      final env = await signedIn(
        tester,
        stubs: (env) {
          env.backend.on('GET', '/restaurants', (r) {
            return ok(
              Fx.page(
                [
                  Fx.restaurant(name: 'Green Fork', distance: 120, eligible: 2),
                  Fx.restaurant(id: 'r2', name: 'Harbor Grill', distance: 1500, eligible: 0, serving: false),
                ],
                extra: {'context': Fx.context()},
              ),
            );
          });
        },
      );
      await openTab(tester, l.navDiscover);
      expect(find.text('Green Fork'), findsWidgets);
      expect(find.text('120 m'), findsWidgets);
      expect(find.text('1.5 km'), findsOneWidget);
      expect(find.text(l.eligibleMenus(2)), findsWidgets);
      expect(find.text(l.eligibleMenus(0)), findsOneWidget);
      expect(find.text(l.notServingNow), findsWidgets);
      final q = env.backend.calls('GET', '/restaurants').last.queryParameters;
      expect(q['latitude'], 40.3777);
      expect(q['sortBy'], 'distance');
    });

    testWidgets('search and plan/availability filters are sent to the API', (tester) async {
      final env = await signedIn(tester);
      await openTab(tester, l.navDiscover);
      await tester.enterText(find.byKey(const Key('discover.search')), 'green');
      await tester.pump(const Duration(milliseconds: 500));
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('filter.eligible')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('filter.eligible')));
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('filter.available')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('filter.available')));
      await settle(tester);
      final q = env.backend.calls('GET', '/restaurants').last.queryParameters;
      expect(q['search'], 'green');
      expect(q['eligibleOnly'], 'true');
      expect(q['availableNow'], 'true');
    });

    testWidgets('empty results explain what to change', (tester) async {
      await signedIn(tester, stubs: (env) => env.backend.reply('GET', '/restaurants', Fx.page(const [], extra: {'context': Fx.context()})));
      await openTab(tester, l.navDiscover);
      expect(find.text(l.discoverEmpty), findsWidgets);
      expect(find.text(l.discoverEmptyBody), findsOneWidget);
    });

    testWidgets('map view shows markers and can search the visible area', (tester) async {
      final env = await signedIn(tester);
      await openTab(tester, l.navDiscover);
      await tester.tap(find.byIcon(Icons.map_outlined));
      await settle(tester);
      expect(find.text('marker:Green Fork'), findsOneWidget);
      await tester.tap(find.text(l.discoverSearchThisArea));
      await settle(tester);
      final q = env.backend.calls('GET', '/restaurants').last.queryParameters;
      expect(q['minLatitude'], 40.3);
      expect(q['maxLongitude'], 50.0);
      expect(q.containsKey('radiusKm'), isFalse);
    });

    testWidgets('network failure shows the offline state with retry', (tester) async {
      final env = await signedIn(tester, stubs: (env) => env.backend.error('GET', '/restaurants', 500, 'INTERNAL_ERROR'));
      await openTab(tester, l.navDiscover);
      expect(find.text(l.errorServer), findsWidgets);
      env.backend.reply('GET', '/restaurants', Fx.page([Fx.restaurant()], extra: {'context': Fx.context()}));
      await tester.tap(find.text(l.commonRetry).first);
      await settle(tester);
      expect(find.text('Green Fork'), findsWidgets);
    });
  });

  group('branch and menu selection', () {
    void stubBranch(TestEnv env) {
      env.backend.reply('GET', '/branches/b1', Fx.branchDetail());
      env.backend.reply('GET', '/branches/b1/menus', {
        'context': Fx.context(),
        'items': [
          Fx.menu(id: 'm1', name: 'Biznes nahar'),
          Fx.menu(id: 'm2', name: 'Premium nahar', eligible: false),
          Fx.menu(id: 'm3', name: 'Səhər menyusu', available: false),
        ],
      });
    }

    Future<TestEnv> openBranch(WidgetTester tester) async {
      final env = await signedIn(tester, stubs: stubBranch);
      final router = tester.element(find.byType(NavigationBar));
      unawaited(GoRouterHelper(router).push('/branches/b1'));
      await settle(tester);
      return env;
    }

    testWidgets('labels each menu: included, upgrade required, unavailable', (tester) async {
      await openBranch(tester);
      expect(find.text(l.menuIncluded), findsOneWidget);
      expect(find.text(l.menuUpgradeRequired), findsOneWidget);
      await tester.scrollUntilVisible(find.text(l.menuUnavailable), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text(l.menuUnavailable), findsOneWidget);
      expect(find.text(l.reasonOutsideHours), findsOneWidget);
    });

    testWidgets('only an eligible, available menu can be selected for a QR code', (tester) async {
      final env = await openBranch(tester);
      env.backend.reply('POST', '/qr/generate', Fx.qrToken(expiresAt: DateTime.now().add(const Duration(seconds: 30))));
      env.backend.reply('GET', '/qr/status/qt1', {'tokenId': 'qt1', 'status': 'ACTIVE', 'expiresAt': DateTime.now().toUtc().toIso8601String()});
      // The single redeemable menu is pre-selected; the others offer no selection control.
      final menu2 = find.byKey(const Key('menu.m2'));
      expect(find.descendant(of: menu2, matching: find.byType(IconButton)), findsNothing);
      final getQr = tester.widget<FilledButton>(find.byKey(const Key('branch.getQr')));
      expect(getQr.onPressed, isNotNull);
      await tester.tap(find.byKey(const Key('branch.getQr')));
      await settle(tester);
      expect(find.byType(QrScreen), findsOneWidget);
      final body = env.backend.calls('POST', '/qr/generate').single.data as Map;
      expect(body['branchId'], 'b1');
      expect(body['lunchMenuId'], 'm1');
      await unmount(tester);
    });

    testWidgets('no QR button is enabled when nothing is redeemable', (tester) async {
      await signedIn(
        tester,
        stubs: (env) {
          env.backend.reply('GET', '/branches/b1', Fx.branchDetail());
          env.backend.reply('GET', '/branches/b1/menus', {
            'context': Fx.context(),
            'items': [Fx.menu(id: 'm2', eligible: false), Fx.menu(id: 'm3', available: false)],
          });
        },
      );
      unawaited(GoRouterHelper(tester.element(find.byType(NavigationBar))).push('/branches/b1'));
      await settle(tester);
      final getQr = tester.widget<FilledButton>(find.byKey(const Key('branch.getQr')));
      expect(getQr.onPressed, isNull);
    });

    testWidgets('a menu outside the plan shows the plans that include it', (tester) async {
      final env = await signedIn(
        tester,
        stubs: (env) {
          env.backend.reply('GET', '/menus/m2', {
            ...Fx.menu(id: 'm2', name: 'Premium nahar', eligible: false),
            'branch': {'id': 'b1', 'name': 'Nizami filialı'},
            'restaurant': {'id': 'r1', 'name': 'Green Fork'},
          });
          env.backend.on('GET', '/subscriptions/plans', (r) {
            expect(r.queryParameters['menuId'], 'm2');
            return ok([Fx.plan(id: 'p2', name: 'Premium Quarterly', price: '330')]);
          });
        },
      );
      unawaited(GoRouterHelper(tester.element(find.byType(NavigationBar))).push('/menus/m2?branchId=b1'));
      await settle(tester);
      expect(find.text(l.menuUpgradeRequired), findsOneWidget);
      expect(find.text(l.menuNotIncludedExplanation('Basic Monthly')), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Premium Quarterly'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('Premium Quarterly'), findsOneWidget);
      expect(find.byKey(const Key('menu.getQr')), findsNothing);
      expect(env.backend.calls('GET', '/subscriptions/plans'), hasLength(1));
    });

    testWidgets('a redeemable menu offers the QR code from its detail page', (tester) async {
      await signedIn(tester, stubs: (env) => env.backend.reply('GET', '/menus/m1', Fx.menu()));
      unawaited(GoRouterHelper(tester.element(find.byType(NavigationBar))).push('/menus/m1?branchId=b1'));
      await settle(tester);
      expect(find.text(l.menuIncluded), findsOneWidget);
      expect(find.byKey(const Key('menu.getQr')), findsOneWidget);
      expect(find.text('Mərci şorbası'), findsOneWidget);
    });
  });
}
