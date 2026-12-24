import 'dart:async';

import 'package:business_lunch_partner/core/location/location_service.dart';
import 'package:business_lunch_partner/core/network/api_exception.dart';
import 'package:business_lunch_partner/features/auth/application/session_controller.dart';
import 'package:business_lunch_partner/features/scanner/application/scanner_controller.dart';
import 'package:business_lunch_partner/l10n/generated/app_localizations_az.dart';
import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

/// Runs [body] in fake time with a signed-in manager whose active branch is b1.
void scenario(void Function(FakeAsync async, TestEnv env, ProviderContainer c, void Function(int seconds) advance) body, {void Function(TestEnv env)? stubs}) {
  fakeAsync((async) {
    final env = TestEnv();
    var now = DateTime.utc(2027, 3, 10, 9);
    env.clock = () => now;
    env.seed(signedIn: true);
    async.flushMicrotasks();
    env.backend.on('POST', '/partner/qr/scan', (_) => ok(Fx.verification(expiresAt: now.add(const Duration(seconds: 60)))));
    env.backend.reply('POST', '/partner/qr/confirm', Fx.confirmation());
    stubs?.call(env);
    final c = env.container();
    final subs = [c.listen(sessionControllerProvider, (_, _) {}), c.listen(scannerControllerProvider, (_, _) {})];
    async.elapse(const Duration(milliseconds: 50));
    expect(c.read(sessionControllerProvider).status, SessionStatus.ready);
    void advance(int seconds) {
      for (var i = 0; i < seconds; i++) {
        now = now.add(const Duration(seconds: 1));
        async.elapse(const Duration(seconds: 1));
      }
    }

    body(async, env, c, advance);
    for (final s in subs) {
      s.close();
    }
    c.dispose();
    async.flushTimers(flushPeriodicTimers: false);
  });
}

void main() {
  ScanState state(ProviderContainer c) => c.read(scannerControllerProvider);
  ScannerController ctl(ProviderContainer c) => c.read(scannerControllerProvider.notifier);
  void scan(FakeAsync async, ProviderContainer c, [String value = qrPayload]) {
    unawaited(ctl(c).onDetected(value));
    async.elapse(const Duration(milliseconds: 50));
  }

  group('scan → verify → confirm', () {
    test('sends the raw code, the active branch and this device location; shows the server result', () {
      scenario((async, env, c, advance) {
        scan(async, c);
        expect(state(c).phase, ScanPhase.verified);
        final call = env.backend.calls('POST', '/partner/qr/scan').single;
        final body = call.data as Map;
        expect(body['qrPayload'], qrPayload);
        expect(body['branchId'], 'b1');
        expect((body['scannerLocation'] as Map)['accuracyMeters'], 10.0);
        expect(call.headers['X-Device-Id'], testDeviceId);
        final v = state(c).verification!;
        expect(v.customer.displayName, 'Aysel M.');
        expect(v.menu.items.map((i) => i.name), ['Mərci şorbası', 'Toyuq plov']);
        expect(state(c).secondsLeft, 60);
        expect(env.feedback.successes, 1);
      });
    });

    test('successful confirmation records the lunch on the server', () {
      scenario((async, env, c, advance) {
        scan(async, c);
        unawaited(ctl(c).confirm());
        async.elapse(const Duration(milliseconds: 50));
        expect(state(c).phase, ScanPhase.redeemed);
        expect(state(c).confirmation!.redemption.transactionReference, 'BL-20270310-ABCDE12345');
        expect((env.backend.calls('POST', '/partner/qr/confirm').single.data as Map)['verificationId'], 'v1');
        expect(env.feedback.successes, 2);
        ctl(c).next();
        expect(state(c).phase, ScanPhase.ready);
      });
    });

    test('confirm is sent once even when tapped repeatedly', () {
      scenario((async, env, c, advance) {
        scan(async, c);
        unawaited(ctl(c).confirm());
        unawaited(ctl(c).confirm());
        unawaited(ctl(c).confirm());
        async.elapse(const Duration(milliseconds: 50));
        expect(env.backend.calls('POST', '/partner/qr/confirm'), hasLength(1));
      });
    });

    test('a confirmation lost to the network is retried with the same verification (idempotent)', () {
      var attempts = 0;
      scenario(
        (async, env, c, advance) {
          scan(async, c);
          unawaited(ctl(c).confirm());
          advance(3);
          expect(state(c).phase, ScanPhase.redeemed);
          expect(state(c).confirmation!.replayed, isTrue);
          final ids = env.backend.calls('POST', '/partner/qr/confirm').map((r) => (r.data as Map)['verificationId']).toSet();
          expect(ids, {'v1'});
          expect(attempts, 2);
        },
        stubs: (env) {
          env.backend.on('POST', '/partner/qr/confirm', (r) {
            attempts++;
            if (attempts == 1) throw DioException.connectionError(requestOptions: r, reason: 'offline');
            return ok(Fx.confirmation(replayed: true));
          });
        },
      );
    });

    test('failed confirmation (another device redeemed it) is final, not retried', () {
      scenario((async, env, c, advance) {
        scan(async, c);
        unawaited(ctl(c).confirm());
        advance(3);
        expect(state(c).phase, ScanPhase.failed);
        expect((state(c).error! as ApiException).code, 'QR_ALREADY_USED');
        expect(state(c).confirmRetryable, isFalse);
        expect(env.backend.calls('POST', '/partner/qr/confirm'), hasLength(1));
        expect(env.feedback.failures, 1);
      }, stubs: (env) => env.backend.error('POST', '/partner/qr/confirm', 409, 'QR_ALREADY_USED'));
    });

    test('the confirmation window running out blocks confirming', () {
      scenario((async, env, c, advance) {
        scan(async, c);
        advance(30);
        expect(state(c).secondsLeft, 30);
        advance(31);
        expect(state(c).phase, ScanPhase.failed);
        expect((state(c).error! as ApiException).code, 'VERIFICATION_EXPIRED');
        unawaited(ctl(c).confirm());
        async.elapse(const Duration(milliseconds: 50));
        expect(env.backend.calls('POST', '/partner/qr/confirm'), isEmpty);
      });
    });
  });

  group('rejections come from the server', () {
    for (final (code, status) in [
      ('QR_EXPIRED', 410),
      ('QR_ALREADY_USED', 409),
      ('QR_ALREADY_SCANNED', 409),
      ('QR_BRANCH_MISMATCH', 422),
      ('QR_INVALID', 400),
      ('SUBSCRIPTION_NOT_ACTIVE', 422),
      ('MENU_NOT_IN_PLAN', 403),
      ('LOCATION_OUT_OF_RANGE', 422),
      ('DAILY_LIMIT_REACHED', 422),
      ('LUNCH_NOT_AVAILABLE', 422),
      ('MISSING_PERMISSION', 403),
    ]) {
      test(code, () {
        scenario((async, env, c, advance) {
          scan(async, c);
          expect(state(c).phase, ScanPhase.failed);
          expect((state(c).error! as ApiException).code, code);
          expect(state(c).verification, isNull);
          expect(env.feedback.failures, 1);
        }, stubs: (env) => env.backend.error('POST', '/partner/qr/scan', status, code));
      });
    }

    test('an unauthorized branch triggers re-reading the assignment', () {
      scenario((async, env, c, advance) {
        final before = env.backend.calls('GET', '/partner/branches').length;
        scan(async, c);
        expect((state(c).error! as ApiException).code, 'BRANCH_NOT_AUTHORIZED');
        expect(env.backend.calls('GET', '/partner/branches').length, before + 1);
      }, stubs: (env) => env.backend.error('POST', '/partner/qr/scan', 403, 'BRANCH_NOT_AUTHORIZED'));
    });

    test('text that is not a Business Lunch code never reaches the server', () {
      scenario((async, env, c, advance) {
        scan(async, c, 'https://example.com/menu');
        expect(state(c).phase, ScanPhase.failed);
        expect(state(c).error, isA<NotPlatformCode>());
        expect(env.backend.calls('POST', '/partner/qr/scan'), isEmpty);
      });
    });

    test('location problems stop before any request', () {
      scenario((async, env, c, advance) {
        scan(async, c);
        expect(state(c).phase, ScanPhase.failed);
        expect(state(c).error, isA<LocationFailure>());
        expect(env.backend.calls('POST', '/partner/qr/scan'), isEmpty);
      }, stubs: (env) => env.location.error = const LocationFailure(LocationFailureKind.permissionDenied));
    });
  });

  group('concurrent and duplicate scans', () {
    test('detections while a code is being handled are ignored (loading lock)', () {
      scenario((async, env, c, advance) {
        for (var i = 0; i < 5; i++) {
          unawaited(ctl(c).onDetected(qrPayload));
          unawaited(ctl(c).onDetected('$qrPayload$i'));
        }
        async.elapse(const Duration(milliseconds: 50));
        expect(env.backend.calls('POST', '/partner/qr/scan'), hasLength(1));
        expect(env.location.calls, 1);
      });
    });

    test('the same code is not resubmitted right after a result, but can be after a pause', () {
      scenario((async, env, c, advance) {
        scan(async, c);
        ctl(c).next();
        scan(async, c);
        expect(env.backend.calls('POST', '/partner/qr/scan'), hasLength(1));
        advance(5);
        scan(async, c);
        expect(env.backend.calls('POST', '/partner/qr/scan'), hasLength(2));
      }, stubs: (env) => env.backend.error('POST', '/partner/qr/scan', 409, 'QR_ALREADY_USED'));
    });
  });

  group('scanner screen', () {
    final l = AppLocalizationsAz();

    Future<TestEnv> open(WidgetTester tester, void Function(TestEnv env) stubs) async {
      final env = TestEnv();
      await env.seed(signedIn: true);
      env.stubDashboard();
      stubs(env);
      await env.pump(tester);
      unawaited(GoRouterHelper(tester.element(find.byType(NavigationBar))).push('/scan'));
      await settle(tester);
      return env;
    }

    testWidgets('shows guidance, then the verified summary with a clear confirm action', (tester) async {
      final env = await open(tester, (env) {
        env.backend.on('POST', '/partner/qr/scan', (_) => ok(Fx.verification(expiresAt: DateTime.now().add(const Duration(seconds: 60)))));
        env.backend.reply('POST', '/partner/qr/confirm', Fx.confirmation());
      });
      expect(find.text(l.scanGuidance), findsOneWidget);
      expect(find.text(l.scanBranch('Nizami filialı')), findsOneWidget);
      env.camera.emit(qrPayload);
      await settle(tester);
      expect(find.text(l.scanVerifiedTitle), findsOneWidget);
      expect(find.text('Biznes nahar'), findsWidgets);
      expect(find.text('Toyuq plov'), findsOneWidget);
      expect(find.text('Aysel M.'), findsOneWidget);
      expect(find.text('Basic Monthly'), findsOneWidget);
      expect(env.camera.paused, isTrue);

      await tester.tap(find.byKey(const Key('scan.confirm')));
      await settle(tester);
      expect(find.text(l.scanRedeemedTitle), findsOneWidget);
      await tester.tap(find.byKey(const Key('scan.next')));
      await settle(tester);
      expect(find.text(l.scanGuidance), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('expired code shows the localized reason and lets staff scan the next customer', (tester) async {
      final env = await open(tester, (env) => env.backend.error('POST', '/partner/qr/scan', 410, 'QR_EXPIRED'));
      env.camera.emit(qrPayload);
      await settle(tester);
      expect(find.text(l.scanFailedTitle), findsOneWidget);
      expect(find.text(l.errQR_EXPIRED), findsOneWidget);
      expect(find.byKey(const Key('scan.confirm')), findsNothing);
      await tester.tap(find.byKey(const Key('scan.next')));
      await settle(tester);
      expect(find.text(l.scanGuidance), findsOneWidget);
    });

    testWidgets('duplicate (already used) and wrong-branch codes are explained', (tester) async {
      var code = 'QR_ALREADY_USED';
      final env = await open(tester, (env) => env.backend.on('POST', '/partner/qr/scan', (_) => apiError(code == 'QR_ALREADY_USED' ? 409 : 422, code)));
      env.camera.emit(qrPayload);
      await settle(tester);
      expect(find.text(l.errQR_ALREADY_USED), findsOneWidget);
      await tester.tap(find.byKey(const Key('scan.next')));
      await settle(tester);
      code = 'QR_BRANCH_MISMATCH';
      env.camera.emit('$qrPayload-other');
      await settle(tester);
      expect(find.text(l.errQR_BRANCH_MISMATCH), findsOneWidget);
    });

    testWidgets('a lost confirmation offers retrying the same verification', (tester) async {
      final env = await open(tester, (env) {
        env.backend.on('POST', '/partner/qr/scan', (_) => ok(Fx.verification(expiresAt: DateTime.now().add(const Duration(seconds: 60)))));
        env.backend.on('POST', '/partner/qr/confirm', (r) => throw DioException.connectionError(requestOptions: r, reason: 'offline'));
      });
      env.camera.emit(qrPayload);
      await settle(tester);
      await tester.tap(find.byKey(const Key('scan.confirm')));
      await settle(tester, frames: 60);
      expect(find.text(l.errNoInternet), findsOneWidget);
      expect(find.byKey(const Key('scan.retryConfirm')), findsOneWidget);
      env.backend.reply('POST', '/partner/qr/confirm', Fx.confirmation(replayed: true));
      await tester.tap(find.byKey(const Key('scan.retryConfirm')));
      await settle(tester);
      expect(find.text(l.scanRedeemedTitle), findsOneWidget);
      expect(env.backend.calls('POST', '/partner/qr/confirm').map((r) => (r.data as Map)['verificationId']).toSet(), {'v1'});
    });
  });
}
