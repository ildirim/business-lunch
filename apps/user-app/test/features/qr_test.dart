import 'dart:async';

import 'package:business_lunch_user/core/location/location_service.dart';
import 'package:business_lunch_user/core/network/api_exception.dart';
import 'package:business_lunch_user/features/qr/application/qr_controller.dart';
import 'package:business_lunch_user/l10n/generated/app_localizations_az.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

const request = QrRequest(branchId: 'b1', menuId: 'm1');

/// Runs [body] in fake time with a clock that follows it.
void qrScenario(
  void Function(FakeAsync async, TestEnv env, ProviderContainer container, void Function(int seconds) advance) body, {
  void Function(TestEnv env)? stubs,
}) {
  fakeAsync((async) {
    final env = TestEnv();
    var now = DateTime.utc(2027, 3, 10, 9);
    env.clock = () => now;
    env.seed(signedIn: true, deviceBound: true);
    async.flushMicrotasks();
    env.backend.on(
      'POST',
      '/qr/generate',
      (_) => ok(Fx.qrToken(tokenId: 'qt${env.backend.calls('POST', '/qr/generate').length}', expiresAt: now.add(const Duration(seconds: 30)))),
    );
    env.backend.on('GET', '/qr/status/qt1', (_) => ok({'tokenId': 'qt1', 'status': 'ACTIVE', 'expiresAt': now.toIso8601String()}));
    stubs?.call(env);
    final container = env.container();
    final sub = container.listen(qrControllerProvider(request), (_, _) {});
    void advance(int seconds) {
      for (var i = 0; i < seconds; i++) {
        now = now.add(const Duration(seconds: 1));
        async.elapse(const Duration(seconds: 1));
      }
    }

    async.elapse(const Duration(milliseconds: 10));
    body(async, env, container, advance);
    sub.close();
    container.dispose();
    async.flushTimers(flushPeriodicTimers: false);
  });
}

void main() {
  final l = AppLocalizationsAz();

  group('QR controller', () {
    QrState state(ProviderContainer c) => c.read(qrControllerProvider(request));

    test('asks the API for a code with a fresh precise location and the device proof', () {
      qrScenario((async, env, c, advance) {
        expect(state(c).phase, QrPhase.active);
        expect(state(c).secondsLeft, 30);
        expect(state(c).token!.qrPayload, 'BLQR.opaque-qt1.sig');
        final call = env.backend.calls('POST', '/qr/generate').single;
        final body = call.data as Map;
        expect(body['branchId'], 'b1');
        expect(body['lunchMenuId'], 'm1');
        expect(body['location'], {
          'latitude': 40.3778,
          'longitude': 49.8921,
          'accuracyMeters': 12.0,
          'capturedAt': '2027-03-10T09:00:00.000Z',
          'isMocked': false,
        });
        expect(call.headers['X-Device-Secret'], 'secret-1');
        expect(call.headers['X-Device-Id'], testDeviceId);
        expect(env.location.preciseCalls, 1);
      });
    });

    test('counts down to expiry', () {
      qrScenario((async, env, c, advance) {
        advance(10);
        expect(state(c).secondsLeft, 20);
        advance(19);
        expect(state(c).secondsLeft, 1);
      });
    });

    test('replaces an expired code automatically at most twice, then stops', () {
      qrScenario((async, env, c, advance) {
        advance(31);
        expect(state(c).phase, QrPhase.active);
        expect(state(c).refreshedAutomatically, isTrue);
        expect(env.backend.calls('POST', '/qr/generate'), hasLength(2));
        advance(31);
        expect(env.backend.calls('POST', '/qr/generate'), hasLength(3));
        advance(31);
        expect(state(c).phase, QrPhase.expired);
        // No unlimited refresh: time passes, no further tokens are requested.
        advance(120);
        expect(env.backend.calls('POST', '/qr/generate'), hasLength(3));
        expect(env.location.preciseCalls, 3);

        // The user asks again explicitly: a new code and a fresh auto-refresh budget.
        c.read(qrControllerProvider(request).notifier).generate();
        async.elapse(const Duration(milliseconds: 10));
        expect(state(c).phase, QrPhase.active);
        expect(state(c).autoRefreshes, 0);
        expect(env.backend.calls('POST', '/qr/generate'), hasLength(4));
      });
    });

    test('only one generation request runs at a time', () {
      qrScenario((async, env, c, advance) {
        env.location.preciseDelay = const Duration(seconds: 2);
        final notifier = c.read(qrControllerProvider(request).notifier);
        notifier.generate();
        notifier.generate();
        notifier.generate();
        async.elapse(const Duration(milliseconds: 10));
        expect(state(c).phase, QrPhase.locating);
        advance(3);
        expect(env.backend.calls('POST', '/qr/generate'), hasLength(2)); // initial + one manual
        expect(env.location.preciseCalls, 2);
      });
    });

    test('confirms the redemption from the status endpoint and stops polling', () {
      qrScenario((async, env, c, advance) {
        env.backend.reply('GET', '/qr/status/qt1', {'tokenId': 'qt1', 'status': 'REDEEMED', 'expiresAt': '2027-03-10T09:00:30.000Z', 'redemptionId': 'x1'});
        advance(2);
        expect(state(c).phase, QrPhase.redeemed);
        final polls = env.backend.calls('GET', '/qr/status/qt1').length;
        advance(20);
        expect(env.backend.calls('GET', '/qr/status/qt1'), hasLength(polls));
      });
    });

    test('a scanned code is never replaced automatically', () {
      qrScenario((async, env, c, advance) {
        env.backend.reply('GET', '/qr/status/qt1', {'tokenId': 'qt1', 'status': 'SCANNED', 'expiresAt': '2027-03-10T09:00:30.000Z'});
        advance(2);
        expect(state(c).phase, QrPhase.scanned);
        advance(40);
        expect(env.backend.calls('POST', '/qr/generate'), hasLength(1));
      });
    });

    test('location problems stop before any request is made', () {
      for (final kind in LocationFailureKind.values) {
        qrScenario((async, env, c, advance) {
          expect(state(c).phase, QrPhase.failed);
          expect((state(c).error! as LocationFailure).kind, kind);
          expect(env.backend.calls('POST', '/qr/generate'), isEmpty);
        }, stubs: (env) => env.location.preciseError = LocationFailure(kind));
      }
    });

    test('server-side refusals are surfaced, never replaced by a local code', () {
      for (final code in [
        'LOCATION_OUT_OF_RANGE',
        'MENU_NOT_IN_PLAN',
        'NO_ACTIVE_SUBSCRIPTION',
        'DAILY_LIMIT_REACHED',
        'LUNCH_NOT_AVAILABLE',
        'DEVICE_NOT_VERIFIED',
      ]) {
        qrScenario((async, env, c, advance) {
          expect(state(c).phase, QrPhase.failed, reason: code);
          expect((state(c).error! as ApiException).code, code);
          expect(state(c).token, isNull);
          advance(60);
          expect(env.backend.calls('POST', '/qr/generate'), hasLength(1), reason: 'no automatic retries after $code');
        }, stubs: (env) => env.backend.error('POST', '/qr/generate', 422, code));
      }
    });
  });

  group('QR screen', () {
    Future<TestEnv> open(WidgetTester tester, void Function(TestEnv env) stubs) async {
      final env = TestEnv();
      await env.seed(signedIn: true, deviceBound: true);
      env.stubHome();
      env.backend.reply('GET', '/subscriptions/plans', [Fx.plan()]);
      stubs(env);
      await env.pump(tester);
      unawaited(GoRouterHelper(tester.element(find.byType(NavigationBar))).push('/qr?branchId=b1&menuId=m1'));
      await settle(tester);
      return env;
    }

    testWidgets('shows the opaque token as a QR image with a countdown', (tester) async {
      await open(tester, (env) {
        env.backend.reply('POST', '/qr/generate', Fx.qrToken(expiresAt: DateTime.now().add(const Duration(seconds: 30))));
        env.backend.reply('GET', '/qr/status/qt1', {'tokenId': 'qt1', 'status': 'ACTIVE', 'expiresAt': DateTime.now().toUtc().toIso8601String()});
      });
      final qr = tester.widget<QrImageView>(find.byKey(const Key('qr.image')));
      expect(qr, isNotNull);
      expect(tester.widget<Text>(find.byKey(const Key('qr.countdown'))).data, anyOf(l.qrExpiresIn(30), l.qrExpiresIn(29)));
      expect(find.text(l.qrShowToStaff), findsOneWidget);
      expect(find.text('Biznes nahar'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('blocked location permission explains and opens the app settings', (tester) async {
      late TestEnv env;
      env = await open(tester, (e) => e.location.preciseError = const LocationFailure(LocationFailureKind.permissionDeniedForever));
      expect(find.text(l.locationDeniedForever), findsOneWidget);
      await tester.tap(find.text(l.commonOpenSettings));
      await settle(tester);
      expect(env.location.settingsOpened, 1);
    });

    testWidgets('GPS off asks to enable location services', (tester) async {
      await open(tester, (e) => e.location.preciseError = const LocationFailure(LocationFailureKind.serviceDisabled));
      expect(find.text(l.locationDisabled), findsOneWidget);
    });

    testWidgets('too far from the branch shows the distance and allows retry', (tester) async {
      final env = await open(
        tester,
        (e) => e.backend.error('POST', '/qr/generate', 422, 'LOCATION_OUT_OF_RANGE', details: {'distanceMeters': 640, 'maxDistanceMeters': 200}),
      );
      expect(find.text(l.locationTooFar('640 m')), findsOneWidget);
      await tester.tap(find.byKey(const Key('qr.retry')));
      await settle(tester);
      expect(env.backend.calls('POST', '/qr/generate'), hasLength(2));
    });

    testWidgets('a menu outside the plan offers choosing a plan', (tester) async {
      await open(tester, (e) => e.backend.error('POST', '/qr/generate', 403, 'MENU_NOT_IN_PLAN'));
      expect(find.text(l.errorMenuNotInPlan), findsOneWidget);
      expect(find.text(l.homeChoosePlan), findsOneWidget);
    });

    testWidgets('expired subscription and used-up limits are explained', (tester) async {
      await open(tester, (e) => e.backend.error('POST', '/qr/generate', 403, 'NO_ACTIVE_SUBSCRIPTION'));
      expect(find.text(l.errorNoActiveSubscription), findsOneWidget);
    });

    testWidgets('daily limit reached', (tester) async {
      await open(tester, (e) => e.backend.error('POST', '/qr/generate', 422, 'DAILY_LIMIT_REACHED'));
      expect(find.text(l.errorDailyLimit), findsOneWidget);
    });
  });
}
