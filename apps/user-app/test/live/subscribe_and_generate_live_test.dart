/// Live scenario, stage 2 (Scenarios C, D 1–6 and E): two B2C subscribers register, buy plans
/// (one with the promo code), find the restaurant, are refused an ineligible menu, and generate
/// lunch QR codes. Uses the app's own repositories against the running backend.
library;

import 'dart:convert';
import 'dart:math';

import 'package:business_lunch_user/core/location/location_service.dart';
import 'package:business_lunch_user/core/maps/geo_point.dart';
import 'package:business_lunch_user/core/network/api_exception.dart';
import 'package:business_lunch_user/core/storage/token_storage.dart';
import 'package:business_lunch_user/features/auth/data/auth_repository.dart';
import 'package:business_lunch_user/features/discovery/data/discovery_models.dart';
import 'package:business_lunch_user/features/discovery/data/discovery_repository.dart';
import 'package:business_lunch_user/features/history/data/history_repository.dart';
import 'package:business_lunch_user/features/qr/data/qr_repository.dart';
import 'package:business_lunch_user/features/subscriptions/data/subscription_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'live_support.dart';

LocationFix at(Map<String, dynamic> branch, {double northMeters = 0}) => LocationFix(
  latitude: (branch['latitude'] as num).toDouble() + northMeters / 111320,
  longitude: (branch['longitude'] as num).toDouble(),
  accuracyMeters: 12,
  capturedAt: DateTime.now(),
  isMocked: false,
);

Future<ApiException> refused(Future<Object?> call) async {
  try {
    await call;
  } on ApiException catch (e) {
    return e;
  }
  fail('expected the API to refuse the request');
}

void main() {
  test('Scenario C, D and E through the user app', () async {
    final state = readState();
    final run = state['runId'] as String;
    final branches = (state['branches'] as List).cast<Map<String, dynamic>>();
    final menus = (state['menus'] as List).cast<Map<String, dynamic>>();
    String menuId(String tier, int branch) => menus.firstWhere((m) => m['tier'] == tier && m['branchId'] == branches[branch]['id'])['id'] as String;
    final users = <Map<String, dynamic>>[];

    for (final (index, planKey, promo) in [(0, 'standardPlanId', true), (1, 'premiumPlanId', false)]) {
      final session = AppSession();
      final auth = AuthRepository(session.api);
      final subs = SubscriptionRepository(session.api);
      final email = 'qa.${run.toLowerCase()}.$index@example.com';
      final phone = '+99455${Random().nextInt(8999999) + 1000000}';
      const password = 'LivePass2027x';

      // Registration (B2C) and the one-device binding.
      final registered = await auth.register(fullName: 'QA Subscriber $index', email: email, phone: phone, password: password);
      expect(registered.user.accountType, 'B2C');
      await session.tokens.write(SessionTokens(accessToken: registered.tokens.accessToken, refreshToken: registered.tokens.refreshToken));
      final deviceId = await session.identity.getOrCreate();
      final binding = await auth.registerDevice(deviceId: deviceId, platform: 'ANDROID', model: 'live-run', password: password);
      await session.credentials.save(registered.user.id, binding.deviceSecret);

      // Login works with the same credentials.
      final login = await auth.login(login: email, password: password, deviceId: deviceId);
      expect(login.deviceBound, isTrue);
      await session.tokens.write(SessionTokens(accessToken: login.tokens.accessToken, refreshToken: login.tokens.refreshToken));

      final planId = state[planKey] as String;
      final plans = await subs.plans();
      expect(plans.map((p) => p.id), containsAll([state['standardPlanId'], state['premiumPlanId']]));
      final plan = await subs.plan(planId);
      expect(plan.menus.every((m) => m.branch.restaurant.id == state['restaurantId']), isTrue);

      String? code;
      if (promo) {
        code = state['promoCode'] as String;
        final preview = await subs.validatePromo(code: code, planId: planId);
        expect(preview.valid, isTrue);
        expect(double.parse(preview.discountAmount!), closeTo(double.parse(plan.price) * 0.1, 0.001));
      }

      // Purchase: pending until the provider confirms; a retried request returns the same purchase.
      final key = 'live-$run-$index';
      final purchase = await subs.purchase(planId: planId, promoCode: code, idempotencyKey: key);
      expect(purchase.subscription.status, 'PENDING_PAYMENT');
      expect(purchase.requiresPayment, isTrue);
      final retried = await subs.purchase(planId: planId, promoCode: code, idempotencyKey: key);
      expect(retried.subscription.id, purchase.subscription.id);
      expect((await subs.mine()).active, isNull, reason: 'not active before the payment is confirmed');

      // The sandbox provider sends its signed webhook; the backend verifies it and activates.
      await subs.completeSandboxPayment(purchase.payment!.id, succeed: true);
      expect((await subs.payment(purchase.payment!.id)).status, 'SUCCEEDED');
      final mine = await subs.mine();
      expect(mine.active, isNotNull);
      final active = mine.active!;
      expect(active.planId, planId);
      expect(active.status, 'ACTIVE');
      expect(active.durationMonths, 1);
      expect(double.parse(active.totalPrice), closeTo(double.parse(plan.price) * (promo ? 0.9 : 1), 0.001));
      expect(active.usage!.remaining.today, 1);
      expect(active.endsAt!.difference(active.startsAt!).inDays, inInclusiveRange(28, 31));

      users.add({'index': index, 'email': email, 'password': password, 'deviceId': deviceId, 'userId': registered.user.id, 'deviceSecret': binding.deviceSecret, 'session': session});
    }

    // Scenario D (discovery → restaurant → branch → eligible menu) for the Standard subscriber.
    final a = users[0]['session'] as AppSession;
    final discovery = DiscoveryRepository(a.api);
    final branch0 = branches[0];
    final origin = GeoPoint((branch0['latitude'] as num).toDouble(), (branch0['longitude'] as num).toDouble());
    final found = await discovery.search(RestaurantQuery(origin: origin, radiusKm: 2, eligibleOnly: true, availableNow: true));
    final row = found.page.items.firstWhere((r) => r.id == state['restaurantId']);
    expect(row.nearestBranch!.id, branch0['id']);
    expect(row.distanceMeters, lessThan(50));
    expect(row.eligibleMenuCount, greaterThanOrEqualTo(1));
    final restaurant = await discovery.restaurant(row.id, origin: origin);
    expect(restaurant.branches, hasLength(2));
    final branchMenus = await discovery.branchMenus(branch0['id'] as String);
    final access = {for (final m in branchMenus.items) m.id: m.access};
    expect(access[menuId('STANDARD', 0)], MenuAccess.included);
    expect(access[menuId('PREMIUM', 0)], MenuAccess.upgradeRequired);
    final upgrades = await SubscriptionRepository(a.api).plans(menuId: menuId('PREMIUM', 0));
    expect(upgrades.map((p) => p.id), contains(state['premiumPlanId']));
    expect(upgrades.map((p) => p.id), isNot(contains(state['standardPlanId'])));

    // Scenario E: the Standard plan cannot reach the Premium menu; nothing is redeemed.
    final qrA = QrRepository(a.api);
    final premiumRefusal = await refused(qrA.generate(branchId: branch0['id'] as String, menuId: menuId('PREMIUM', 0), location: at(branch0)));
    expect(premiumRefusal.code, 'MENU_NOT_IN_PLAN');
    expect((await HistoryRepository(a.api).redemptions(const HistoryQuery())).total, 0);

    // Geofence: 400 m away is refused with the measured distance.
    final far = await refused(qrA.generate(branchId: branch0['id'] as String, menuId: menuId('STANDARD', 0), location: at(branch0, northMeters: 400)));
    expect(far.code, 'LOCATION_OUT_OF_RANGE');
    expect(((far.details as Map)['distanceMeters'] as num).toDouble(), closeTo(400, 15));

    // QR codes for both subscribers (30 s, opaque payload without personal data).
    final b = users[1]['session'] as AppSession;
    final tokenA = await qrA.generate(branchId: branch0['id'] as String, menuId: menuId('STANDARD', 0), location: at(branch0));
    final tokenB = await QrRepository(b.api).generate(branchId: branches[1]['id'] as String, menuId: menuId('PREMIUM', 1), location: at(branches[1]));
    for (final (t, user) in [(tokenA, users[0]), (tokenB, users[1])]) {
      expect(t.ttlSeconds, 30);
      expect(t.expiresAt.difference(DateTime.now()).inSeconds, inInclusiveRange(25, 31));
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(t.qrPayload.split('.')[1])));
      expect(payload, isNot(contains(user['email'] as String)));
      expect(payload, isNot(contains('QA Subscriber')));
    }

    state['users'] = [
      for (final (u, t, menu, branch) in [(users[0], tokenA, menuId('STANDARD', 0), branches[0]['id']), (users[1], tokenB, menuId('PREMIUM', 1), branches[1]['id'])])
        {'email': u['email'], 'password': u['password'], 'deviceId': u['deviceId'], 'userId': u['userId'], 'deviceSecret': u['deviceSecret'], 'tokenId': t.tokenId, 'qrPayload': t.qrPayload, 'menuId': menu, 'branchId': branch, 'generatedAt': DateTime.now().toIso8601String()},
    ];
    writeState(state);
  }, skip: liveSkip, timeout: const Timeout(Duration(minutes: 2)));
}
