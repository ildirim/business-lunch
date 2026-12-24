import 'package:business_lunch_user/features/home/presentation/home_screen.dart';
import 'package:business_lunch_user/l10n/generated/app_localizations_az.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  final l = AppLocalizationsAz();

  group('login', () {
    testWidgets('signs in, binds this device with the password, then opens home', (tester) async {
      final env = TestEnv();
      await env.seed();
      env.stubHome();
      env.backend.on('POST', '/auth/login', (r) {
        final body = r.data as Map;
        expect(body['login'], 'aysel@example.com');
        expect(body['deviceId'], testDeviceId);
        return ok(Fx.auth());
      });
      env.backend.reply('GET', '/users/me', Fx.user());
      env.backend.on('POST', '/users/me/devices', (r) {
        final body = r.data as Map;
        expect(body['password'], 'secret-pass-1');
        expect(body['deviceId'], testDeviceId);
        expect(body['platform'], 'ANDROID');
        return ok({'device': Fx.device(deviceId: testDeviceId), 'deviceSecret': 'device-secret-xyz'}, status: 201);
      });
      await env.pump(tester);

      expect(find.text(l.loginTitle), findsWidgets);
      await tester.enterText(find.byKey(const Key('login.identifier')), 'aysel@example.com');
      await tester.enterText(find.descendant(of: find.byKey(const Key('login.password')), matching: find.byType(EditableText)), 'secret-pass-1');
      await tester.tap(find.byKey(const Key('login.submit')));
      await settle(tester);

      // Not bound yet (no device secret on this installation): one-device explanation.
      expect(find.text(l.deviceTitle), findsOneWidget);
      expect(find.text(l.deviceBody), findsOneWidget);
      await tester.enterText(find.descendant(of: find.byKey(const Key('device.password')), matching: find.byType(EditableText)), 'secret-pass-1');
      await tester.tap(find.byKey(const Key('device.bind')));
      await settle(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(await env.store.read('device_secret'), 'device-secret-xyz');
      expect(await env.store.read('session_tokens'), contains('access-1'));
    });

    testWidgets('wrong password shows a localized error and stays on sign-in', (tester) async {
      final env = TestEnv();
      await env.seed();
      env.backend.error('POST', '/auth/login', 401, 'INVALID_CREDENTIALS');
      await env.pump(tester);
      await tester.enterText(find.byKey(const Key('login.identifier')), '+994 50 123 45 67');
      await tester.enterText(find.descendant(of: find.byKey(const Key('login.password')), matching: find.byType(EditableText)), 'nope');
      await tester.tap(find.byKey(const Key('login.submit')));
      await settle(tester);
      expect(find.text(l.errorInvalidCredentials), findsOneWidget);
      expect((env.backend.calls('POST', '/auth/login').single.data as Map)['login'], '+994501234567');
    });

    testWidgets('empty fields are validated before any request', (tester) async {
      final env = TestEnv();
      await env.seed();
      await env.pump(tester);
      await tester.tap(find.byKey(const Key('login.submit')));
      await settle(tester);
      expect(find.text(l.validationRequired), findsNWidgets(2));
      expect(env.backend.calls('POST', '/auth/login'), isEmpty);
    });

    testWidgets('explains a sign-out caused by binding another device', (tester) async {
      final env = TestEnv();
      await env.seed(signedIn: true);
      env.backend.error('GET', '/users/me', 401, 'SESSION_REVOKED');
      await env.pump(tester);
      expect(find.text(l.noticeSessionRevoked), findsOneWidget);
      expect(env.backend.calls('POST', '/auth/refresh'), isEmpty);
    });
  });

  group('registration', () {
    Future<TestEnv> open(WidgetTester tester) async {
      final env = TestEnv();
      await env.seed();
      await env.pump(tester);
      await tester.tap(find.text(l.loginCreateAccount));
      await settle(tester);
      return env;
    }

    Future<void> fill(WidgetTester tester) async {
      Finder field(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(EditableText));
      await tester.enterText(field('register.name'), 'Aysel Məmmədova');
      await tester.enterText(field('register.phone'), '+994 50 123 45 67');
      await tester.enterText(field('register.email'), 'Aysel@Example.com');
      await tester.enterText(field('register.password'), 'secret-pass-1');
      await tester.enterText(field('register.confirm'), 'secret-pass-1');
    }

    testWidgets('personal account: normalized fields, then device binding', (tester) async {
      final env = await open(tester);
      env.backend.on('POST', '/auth/register', (r) {
        final body = r.data as Map;
        expect(body, {'fullName': 'Aysel Məmmədova', 'email': 'aysel@example.com', 'phone': '+994501234567', 'password': 'secret-pass-1'});
        return ok(Fx.auth(), status: 201);
      });
      await fill(tester);
      await tester.ensureVisible(find.byKey(const Key('register.submit')));
      await tester.tap(find.byKey(const Key('register.submit')));
      await settle(tester);
      expect(find.text(l.deviceTitle), findsOneWidget);
    });

    testWidgets('corporate account requires the invitation code', (tester) async {
      final env = await open(tester);
      env.backend.on('POST', '/auth/register', (r) {
        final body = r.data as Map;
        expect(body['accountType'], 'B2B');
        expect(body['invitationCode'], 'ABCDE12345');
        return ok(
          Fx.auth(
            user: Fx.user(accountType: 'B2B', company: {'id': 'c1', 'displayName': 'Acme'}),
          ),
          status: 201,
        );
      });
      await tester.tap(find.text(l.registerTypeCorporate));
      await settle(tester);
      await fill(tester);
      await tester.ensureVisible(find.byKey(const Key('register.submit')));
      await tester.tap(find.byKey(const Key('register.submit')));
      await settle(tester);
      await tester.scrollUntilVisible(find.text(l.validationRequired), -200, scrollable: find.byType(Scrollable).first);
      expect(find.text(l.validationRequired), findsOneWidget);
      expect(env.backend.calls('POST', '/auth/register'), isEmpty);

      await tester.enterText(find.descendant(of: find.byKey(const Key('register.invitation')), matching: find.byType(EditableText)), 'abcde12345');
      await tester.ensureVisible(find.byKey(const Key('register.submit')));
      await tester.tap(find.byKey(const Key('register.submit')));
      await settle(tester);
      expect(env.backend.calls('POST', '/auth/register'), hasLength(1));
    });

    testWidgets('an invitation for another email is rejected with an explanation', (tester) async {
      final env = await open(tester);
      env.backend.error('POST', '/auth/register', 422, 'INVALID_INVITATION');
      await tester.tap(find.text(l.registerTypeCorporate));
      await settle(tester);
      await tester.enterText(find.descendant(of: find.byKey(const Key('register.invitation')), matching: find.byType(EditableText)), 'ABCDE12345');
      await fill(tester);
      await tester.ensureVisible(find.byKey(const Key('register.submit')));
      await tester.tap(find.byKey(const Key('register.submit')));
      await settle(tester);
      expect(find.text(l.errorInvalidInvitation), findsOneWidget);
    });

    testWidgets('weak password and invalid phone are caught client-side', (tester) async {
      final env = await open(tester);
      Finder field(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(EditableText));
      await fill(tester);
      await tester.enterText(field('register.phone'), '0501234567');
      await tester.enterText(field('register.password'), 'short');
      await tester.ensureVisible(find.byKey(const Key('register.submit')));
      await tester.tap(find.byKey(const Key('register.submit')));
      await settle(tester);
      expect(find.text(l.validationPhone), findsOneWidget);
      expect(find.text(l.validationPassword), findsOneWidget);
      expect(env.backend.calls('POST', '/auth/register'), isEmpty);
    });
  });
}
