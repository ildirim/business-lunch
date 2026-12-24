import 'package:business_lunch_user/features/subscriptions/application/subscription_providers.dart';
import 'package:business_lunch_user/l10n/generated/app_localizations_az.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  final l = AppLocalizationsAz();

  Future<TestEnv> signedIn(WidgetTester tester, {bool active = true, void Function(TestEnv)? stubs}) async {
    final env = TestEnv();
    await env.seed(signedIn: true, deviceBound: true);
    env.stubHome(active: active);
    env.backend.reply('GET', '/subscriptions/plans', [Fx.plan(), Fx.plan(id: 'p2', name: 'Premium Quarterly', price: '330', daily: 2)]);
    stubs?.call(env);
    await env.pump(tester);
    return env;
  }

  void go(WidgetTester tester, String location) => GoRouterHelper(tester.element(find.byType(Scaffold).first)).push(location);

  group('subscription status', () {
    testWidgets('home shows the plan, expiry and remaining lunches', (tester) async {
      await signedIn(tester);
      expect(find.byKey(const Key('home.subscription')), findsOneWidget);
      expect(find.text('Basic Monthly'), findsWidgets);
      expect(find.text(l.homeValidUntil('01.04.2027')), findsOneWidget);
      expect(find.text(l.homeRemainingToday), findsOneWidget);
      expect(find.text('20'), findsOneWidget); // this month
      expect(find.text(l.homeServingNow(1)), findsOneWidget);
      expect(find.byKey(const Key('home.getLunch')), findsOneWidget);
    });

    testWidgets('without a subscription home invites choosing a plan', (tester) async {
      await signedIn(tester, active: false);
      expect(find.byKey(const Key('home.noSubscription')), findsOneWidget);
      expect(find.byKey(const Key('home.getLunch')), findsNothing);
    });

    testWidgets('daily lunch used: the QR action is disabled and explained', (tester) async {
      await signedIn(tester, stubs: (env) => env.backend.reply('GET', '/subscriptions/me', {'active': Fx.subscription(today: 0), 'pending': null}));
      expect(find.text(l.homeNoLunchToday), findsOneWidget);
      expect(tester.widget<FilledButton>(find.byKey(const Key('home.getLunch'))).onPressed, isNull);
    });

    testWidgets('an expired subscription is explained on the subscription tab', (tester) async {
      await signedIn(
        tester,
        active: false,
        stubs: (env) => env.backend.reply('GET', '/subscriptions/history', Fx.page([Fx.subscription(id: 'old', status: 'EXPIRED')])),
      );
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(l.navPlans)));
      await settle(tester);
      expect(find.text(l.subscriptionExpiredNotice('Basic Monthly')), findsOneWidget);
    });

    testWidgets('a pending purchase links to its payment status', (tester) async {
      await signedIn(
        tester,
        active: false,
        stubs: (env) {
          env.backend.reply('GET', '/subscriptions/me', {
            'active': null,
            'pending': Fx.subscription(id: 's2', status: 'PENDING_PAYMENT', payments: [Fx.payment()]),
          });
          env.backend.reply('GET', '/payments/pay1', Fx.payment());
        },
      );
      await tester.tap(find.textContaining(l.homePendingPayment).first);
      await settle(tester);
      expect(find.byKey(const Key('payment.title')), findsOneWidget);
      expect(find.text(l.paymentPending), findsOneWidget);
      await unmount(tester);
    });
  });

  group('plans', () {
    testWidgets('plan details list exactly the restaurants, branches and menus included', (tester) async {
      await signedIn(
        tester,
        active: false,
        stubs: (env) => env.backend.reply(
          'GET',
          '/subscriptions/plans/p1',
          Fx.plan(
            menus: [
              Fx.planMenu(),
              Fx.planMenu(id: 'm9', name: 'Vegan nahar', restaurant: 'Harbor Grill'),
            ],
          ),
        ),
      );
      go(tester, '/plans/p1');
      await settle(tester);
      expect(find.text(l.plansIncludedMenus), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Vegan nahar'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('Green Fork'), findsOneWidget);
      expect(find.text('Harbor Grill'), findsOneWidget);
      expect(find.text('Biznes nahar'), findsOneWidget);
      expect(find.byKey(const Key('plan.buy')), findsOneWidget);
    });

    testWidgets('comparison shows limits and which menus each plan includes', (tester) async {
      await signedIn(
        tester,
        stubs: (env) {
          env.backend.reply('GET', '/subscriptions/plans/p1', Fx.plan(menus: [Fx.planMenu()]));
          env.backend.reply(
            'GET',
            '/subscriptions/plans/p2',
            Fx.plan(
              id: 'p2',
              name: 'Premium Quarterly',
              price: '330',
              daily: null,
              menus: [
                Fx.planMenu(),
                Fx.planMenu(id: 'm9', name: 'Premium menyu'),
              ],
            ),
          );
        },
      );
      go(tester, '/plans/compare?ids=p1,p2');
      await settle(tester);
      expect(find.text('Premium Quarterly'), findsOneWidget);
      expect(find.text(l.commonUnlimited), findsWidgets);
      expect(find.textContaining('Premium menyu'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
      expect(find.byIcon(Icons.remove), findsOneWidget);
    });
  });

  group('checkout and promo code', () {
    Future<TestEnv> openCheckout(WidgetTester tester, void Function(TestEnv) stubs) async {
      final env = await signedIn(
        tester,
        active: false,
        stubs: (env) {
          env.backend.reply('GET', '/subscriptions/plans/p1', Fx.plan(menus: [Fx.planMenu()]));
          stubs(env);
        },
      );
      go(tester, '/plans/p1/checkout');
      await settle(tester);
      return env;
    }

    testWidgets('a valid promo code updates the total from the server preview', (tester) async {
      final env = await openCheckout(tester, (env) {
        env.backend.on('POST', '/subscriptions/validate-promo-code', (r) {
          expect(r.data, {'code': 'WELCOME10', 'planId': 'p1'});
          return ok({
            'valid': true,
            'code': 'WELCOME10',
            'listPrice': '120',
            'discountAmount': '12',
            'totalPrice': '108',
            'userContribution': '108',
            'companyContribution': '0',
            'currency': 'AZN',
          });
        });
      });
      await tester.enterText(find.byKey(const Key('checkout.promo')), 'welcome10');
      await tester.tap(find.byKey(const Key('checkout.applyPromo')));
      await settle(tester);
      expect(find.text(l.checkoutPromoApplied), findsOneWidget);
      expect(find.text('108.00 ₼'), findsOneWidget);
      expect(find.text('− 12.00 ₼'), findsOneWidget);
      expect(env.backend.calls('POST', '/subscriptions/validate-promo-code'), hasLength(1));
    });

    testWidgets('an invalid promo code is explained and not applied', (tester) async {
      await openCheckout(
        tester,
        (env) =>
            env.backend.reply('POST', '/subscriptions/validate-promo-code', {'valid': false, 'code': 'OLD', 'reason': 'PROMO_EXPIRED', 'message': 'expired'}),
      );
      await tester.enterText(find.byKey(const Key('checkout.promo')), 'OLD');
      await tester.tap(find.byKey(const Key('checkout.applyPromo')));
      await settle(tester);
      expect(find.text(l.promoExpired), findsOneWidget);
      expect(find.text(l.checkoutPromoApplied), findsNothing);
      expect(find.text('120.00 ₼'), findsWidgets);
    });

    testWidgets('purchase is created on the server with an idempotency key and leads to payment status', (tester) async {
      final env = await openCheckout(tester, (env) {
        env.backend.reply('POST', '/subscriptions/validate-promo-code', {
          'valid': true,
          'code': 'WELCOME10',
          'listPrice': '120',
          'discountAmount': '12',
          'totalPrice': '108',
          'userContribution': '108',
          'companyContribution': '0',
          'currency': 'AZN',
        });
        env.backend.reply('POST', '/subscriptions/purchase', {
          'subscription': Fx.subscription(id: 's2', status: 'PENDING_PAYMENT'),
          'payment': Fx.payment(),
          'requiresPayment': true,
        }, status: 201);
        env.backend.reply('GET', '/payments/pay1', Fx.payment());
      });
      await tester.enterText(find.byKey(const Key('checkout.promo')), 'WELCOME10');
      await tester.tap(find.byKey(const Key('checkout.applyPromo')));
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('checkout.confirm')));
      await tester.tap(find.byKey(const Key('checkout.confirm')));
      await settle(tester);
      final call = env.backend.calls('POST', '/subscriptions/purchase').single;
      expect(call.data, {'planId': 'p1', 'promoCode': 'WELCOME10'});
      expect(call.headers['Idempotency-Key'], matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(env.payments.started.single.id, 'pay1');
      expect(find.text(l.paymentPending), findsOneWidget);
      // Pending is not active: nothing on screen claims the subscription works yet.
      expect(find.text(l.paymentSucceeded), findsNothing);
      await unmount(tester);
    });

    testWidgets('purchase errors are shown, e.g. company billing not configured', (tester) async {
      await openCheckout(tester, (env) => env.backend.error('POST', '/subscriptions/purchase', 422, 'COMPANY_BILLING_NOT_CONFIGURED'));
      await tester.ensureVisible(find.byKey(const Key('checkout.confirm')));
      await tester.tap(find.byKey(const Key('checkout.confirm')));
      await settle(tester);
      expect(find.text(l.errorCompanyBilling), findsOneWidget);
    });
  });

  group('payment status', () {
    void scenario(void Function(FakeAsync async, TestEnv env, PaymentStatusState Function() state) body, {required void Function(TestEnv env) stubs}) {
      fakeAsync((async) {
        final env = TestEnv();
        env.seed(signedIn: true, deviceBound: true);
        async.flushMicrotasks();
        stubs(env);
        final c = env.container();
        final provider = paymentStatusProvider('pay1');
        final sub = c.listen(provider, (_, _) {});
        async.elapse(const Duration(milliseconds: 50));
        body(async, env, () => c.read(provider));
        sub.close();
        c.dispose();
      });
    }

    test('stays pending until the server confirms; success needs an active subscription from the API', () {
      var status = 'PENDING';
      var active = false;
      scenario(
        (async, env, state) {
          expect(state().view, PaymentView.pending);
          async.elapse(const Duration(seconds: 7));
          expect(state().view, PaymentView.pending);
          expect(env.backend.calls('GET', '/payments/pay1').length, greaterThanOrEqualTo(3));

          // The webhook marked it paid, but the subscription read-back is not active yet.
          status = 'SUCCEEDED';
          async.elapse(const Duration(seconds: 3));
          expect(state().view, PaymentView.succeeded);
          expect(state().subscriptionActive, isFalse);

          active = true;
          async.elapse(const Duration(seconds: 3));
          expect(state().subscriptionActive, isTrue);
          final polls = env.backend.calls('GET', '/payments/pay1').length;
          async.elapse(const Duration(seconds: 30));
          expect(env.backend.calls('GET', '/payments/pay1'), hasLength(polls), reason: 'polling stops once settled');
        },
        stubs: (env) {
          env.backend.on('GET', '/payments/pay1', (_) => ok(Fx.payment(status: status)));
          env.backend.on('GET', '/subscriptions/me', (_) => ok({'active': active ? Fx.subscription(id: 's2') : null, 'pending': null}));
        },
      );
    });

    test('a failed payment is reported as failed', () {
      scenario(
        (async, env, state) {
          expect(state().view, PaymentView.failed);
        },
        stubs: (env) {
          env.backend.reply('GET', '/payments/pay1', Fx.payment(status: 'FAILED'));
          env.backend.reply('GET', '/subscriptions/me', {'active': null, 'pending': null});
        },
      );
    });

    test('cancelling a pending purchase goes through the API', () {
      var status = 'PENDING';
      fakeAsync((async) {
        final env = TestEnv();
        env.seed(signedIn: true, deviceBound: true);
        async.flushMicrotasks();
        env.backend.on('GET', '/payments/pay1', (_) => ok(Fx.payment(status: status)));
        env.backend.on('POST', '/subscriptions/me/pending/cancel', (_) {
          status = 'CANCELLED';
          return ok({'subscription': Fx.subscription(id: 's2', status: 'CANCELLED'), 'payment': Fx.payment(status: 'CANCELLED'), 'requiresPayment': false});
        });
        env.backend.reply('GET', '/subscriptions/me', {'active': null, 'pending': null});
        final c = env.container();
        final provider = paymentStatusProvider('pay1');
        final sub = c.listen(provider, (_, _) {});
        async.elapse(const Duration(milliseconds: 50));
        expect(c.read(provider).view, PaymentView.pending);
        c.read(provider.notifier).cancelPurchase();
        async.elapse(const Duration(milliseconds: 50));
        expect(c.read(provider).view, PaymentView.cancelled);
        expect(env.backend.calls('POST', '/subscriptions/me/pending/cancel'), hasLength(1));
        sub.close();
        c.dispose();
      });
    });

    testWidgets('sandbox (development only) confirmation still waits for the server status', (tester) async {
      var status = 'PENDING';
      final env = await signedIn(
        tester,
        active: false,
        stubs: (env) {
          env.backend.on('GET', '/payments/pay1', (_) => ok(Fx.payment(status: status)));
          env.backend.on('POST', '/payments/pay1/sandbox/complete', (r) {
            expect(r.data, {'outcome': 'succeeded'});
            status = 'SUCCEEDED';
            return ok(Fx.payment(status: 'SUCCEEDED'));
          });
        },
      );
      env.backend.reply('GET', '/subscriptions/me', {'active': Fx.subscription(id: 's2'), 'pending': null});
      go(tester, '/payments/pay1');
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('payment.sandboxApprove')));
      await tester.tap(find.byKey(const Key('payment.sandboxApprove')));
      await settle(tester);
      expect(find.text(l.paymentSucceeded), findsOneWidget);
      expect(find.text(l.paymentSucceededBody), findsOneWidget);
      await unmount(tester);
    });
  });
}
