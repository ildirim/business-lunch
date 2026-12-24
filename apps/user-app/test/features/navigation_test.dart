import 'package:business_lunch_user/features/discovery/presentation/discovery_screen.dart';
import 'package:business_lunch_user/features/history/presentation/history_screen.dart';
import 'package:business_lunch_user/features/home/presentation/home_screen.dart';
import 'package:business_lunch_user/features/profile/presentation/profile_screen.dart';
import 'package:business_lunch_user/features/subscriptions/presentation/plans_screen.dart';
import 'package:business_lunch_user/l10n/generated/app_localizations_az.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_adapter.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  final l = AppLocalizationsAz();

  testWidgets('first launch: onboarding, then sign-in', (tester) async {
    final env = TestEnv();
    await env.seed(onboardingDone: false);
    await env.pump(tester);
    expect(find.text(l.onboardingTitle1), findsOneWidget);
    await tester.tap(find.text(l.commonSkip));
    await settle(tester);
    expect(find.text(l.loginSubtitle), findsOneWidget);
    expect(await env.store.read('onboarding_done'), '1');
  });

  testWidgets('restored session on the bound device opens home; bottom navigation switches tabs', (tester) async {
    final env = TestEnv();
    await env.seed(signedIn: true, deviceBound: true);
    env.stubHome();
    env.backend.reply('GET', '/subscriptions/plans', [Fx.plan()]);
    await env.pump(tester);
    expect(find.byType(HomeScreen), findsOneWidget);

    for (final (label, screen) in [
      (l.navDiscover, DiscoveryScreen),
      (l.navPlans, PlansScreen),
      (l.navHistory, HistoryScreen),
      (l.navProfile, ProfileScreen),
      (l.navHome, HomeScreen),
    ]) {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await settle(tester);
      expect(find.byType(screen), findsOneWidget, reason: label);
    }
  });

  testWidgets('a session without the device secret must re-bind the device', (tester) async {
    final env = TestEnv();
    await env.seed(signedIn: true);
    // The server still lists this device, but the secret is missing (e.g. app data cleared).
    env.backend.reply('GET', '/users/me/devices', [Fx.device(deviceId: testDeviceId)]);
    await env.pump(tester);
    expect(find.text(l.deviceTitle), findsOneWidget);
  });

  testWidgets('starting offline keeps the session and shows the offline state', (tester) async {
    final env = TestEnv();
    await env.seed(signedIn: true, deviceBound: true);
    env.api.dio.httpClientAdapter = ThrowingAdapter();
    await env.pump(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text(l.errorNoInternet), findsWidgets);
    expect(await env.store.read('session_tokens'), isNotNull);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(l.navProfile)));
    await settle(tester);
    expect(find.text(l.errorNoInternet), findsOneWidget);
    expect(find.text(l.commonRetry), findsOneWidget);
  });

  testWidgets('logout returns to sign-in', (tester) async {
    final env = TestEnv();
    await env.seed(signedIn: true, deviceBound: true);
    env.stubHome();
    env.backend.reply('POST', '/auth/logout', null, status: 204);
    await env.pump(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(l.navProfile)));
    await settle(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('profile.logout')), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('profile.logout')));
    await settle(tester);
    await tester.tap(find.text(l.profileLogout).last);
    await settle(tester);
    expect(find.text(l.loginSubtitle), findsOneWidget);
    expect(env.backend.calls('POST', '/auth/logout'), hasLength(1));
    expect(await env.store.read('session_tokens'), isNull);
  });
}
