import 'package:business_lunch_partner/features/branches/presentation/branch_select_screen.dart';
import 'package:business_lunch_partner/features/dashboard/presentation/dashboard_screen.dart';
import 'package:business_lunch_partner/l10n/generated/app_localizations_az.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  final l = AppLocalizationsAz();

  Future<void> signIn(WidgetTester tester, {String login = '+994 50 111 22 33'}) async {
    await tester.enterText(find.byKey(const Key('login.identifier')), login);
    await tester.enterText(find.descendant(of: find.byKey(const Key('login.password')), matching: find.byType(EditableText)), 'secret-pass-1');
    await tester.tap(find.byKey(const Key('login.submit')));
    await settle(tester);
  }

  group('authentication', () {
    testWidgets('signs in with this device id; a single assigned branch is selected automatically', (tester) async {
      final env = TestEnv();
      await env.seed();
      env.stubDashboard();
      env.backend.on('POST', '/partner/auth/login', (r) {
        expect(r.data, {'login': '+994501112233', 'password': 'secret-pass-1', 'deviceId': testDeviceId});
        expect(r.headers.containsKey('Authorization'), isFalse);
        return ok(Fx.login());
      });
      await env.pump(tester);
      await signIn(tester);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Green Fork'), findsWidgets);
      expect(find.text('Nizami filialı'), findsWidgets);
      expect(await env.store.read('staff_session_tokens'), contains('access-1'));
    });

    testWidgets('wrong credentials are explained', (tester) async {
      final env = TestEnv();
      await env.seed();
      env.backend.error('POST', '/partner/auth/login', 401, 'INVALID_CREDENTIALS');
      await env.pump(tester);
      await signIn(tester);
      expect(find.text(l.errINVALID_CREDENTIALS), findsOneWidget);
    });

    testWidgets('an expired session returns to sign-in with a notice', (tester) async {
      final env = TestEnv();
      await env.seed(signedIn: true);
      env.backend.error('GET', '/partner/me', 401, 'INVALID_ACCESS_TOKEN');
      env.backend.error('POST', '/partner/auth/refresh', 401, 'INVALID_REFRESH_TOKEN');
      await env.pump(tester);
      expect(find.text(l.noticeSessionExpired), findsOneWidget);
    });

    testWidgets('logout revokes the session on the server', (tester) async {
      final env = TestEnv();
      await env.seed(signedIn: true);
      env.stubDashboard();
      env.backend.reply('POST', '/partner/auth/logout', null, status: 204);
      await env.pump(tester);
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(l.navMore)));
      await settle(tester);
      await tester.tap(find.byKey(const Key('more.logout')));
      await settle(tester);
      await tester.tap(find.text(l.profileLogout).last);
      await settle(tester);
      expect(find.text(l.loginTitle), findsOneWidget);
      expect((env.backend.calls('POST', '/partner/auth/logout').single.data as Map)['refreshToken'], 'refresh-1');
    });
  });

  group('branch selection', () {
    final two = [Fx.branch(), Fx.branch(id: 'b2', name: 'Gənclik filialı')];

    testWidgets('several branches: staff choose one; the API confirms it before use', (tester) async {
      final env = TestEnv();
      await env.seed(signedIn: true, branches: two);
      env.stubDashboard();
      await env.pump(tester);
      expect(find.byType(BranchSelectScreen), findsOneWidget);
      expect(find.text('Gənclik filialı'), findsOneWidget);
      await tester.tap(find.byKey(const Key('branch.b2')));
      await settle(tester);
      expect(env.backend.calls('GET', '/partner/branches/b2'), hasLength(1));
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(await env.store.read('active_branch_s1'), 'b2');
      expect(env.backend.calls('GET', '/partner/qr/activity').last.queryParameters['branchId'], 'b2');
    });

    testWidgets('a branch the API refuses is not activated', (tester) async {
      final env = TestEnv();
      await env.seed(signedIn: true, branches: two);
      env.backend.error('GET', '/partner/branches/b2', 404, 'BRANCH_NOT_FOUND');
      await env.pump(tester);
      await tester.tap(find.byKey(const Key('branch.b2')));
      await settle(tester);
      expect(find.byType(BranchSelectScreen), findsOneWidget);
      expect(find.text(l.errBRANCH_NOT_AUTHORIZED), findsOneWidget);
      expect(await env.store.read('active_branch_s1'), isNull);
    });

    testWidgets('a saved branch that is no longer assigned must be chosen again', (tester) async {
      final env = TestEnv();
      await env.seed(signedIn: true, branches: two, savedBranch: 'b-removed');
      await env.pump(tester);
      expect(find.byType(BranchSelectScreen), findsOneWidget);
    });

    testWidgets('the saved branch is restored when still assigned', (tester) async {
      final env = TestEnv();
      await env.seed(signedIn: true, branches: two, savedBranch: 'b2');
      env.stubDashboard();
      await env.pump(tester);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.text('Gənclik filialı'), findsWidgets);
    });

    testWidgets('no assigned branches: nothing can be scanned', (tester) async {
      final env = TestEnv();
      await env.seed(signedIn: true, branches: const []);
      await env.pump(tester);
      expect(find.text(l.branchNoneAssigned), findsOneWidget);
    });
  });
}
