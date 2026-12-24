/// Live scenario, stage 4 (Scenario D 12–13): after the partner app confirmed the lunch, the
/// subscriber sees the redeemed status and the history entry, and the daily limit applies.
library;

import 'package:business_lunch_user/core/location/location_service.dart';
import 'package:business_lunch_user/core/network/api_exception.dart';
import 'package:business_lunch_user/core/storage/token_storage.dart';
import 'package:business_lunch_user/features/auth/data/auth_repository.dart';
import 'package:business_lunch_user/features/history/data/history_repository.dart';
import 'package:business_lunch_user/features/qr/data/qr_repository.dart';
import 'package:business_lunch_user/features/subscriptions/data/subscription_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'live_support.dart';

void main() {
  test('the subscriber sees the redemption', () async {
    final state = readState();
    final user = ((state['users'] as List).first as Map).cast<String, dynamic>();
    final session = AppSession(deviceId: user['deviceId'] as String);
    final login = await AuthRepository(session.api).login(login: user['email'] as String, password: user['password'] as String, deviceId: user['deviceId'] as String);
    expect(login.deviceBound, isTrue);
    await session.tokens.write(SessionTokens(accessToken: login.tokens.accessToken, refreshToken: login.tokens.refreshToken));
    await session.credentials.save(user['userId'] as String, user['deviceSecret'] as String);

    final status = await QrRepository(session.api).status(user['tokenId'] as String);
    expect(status.status, 'REDEEMED');
    expect(status.redemptionId, (state['redemptionIds'] as List).first);

    final history = await HistoryRepository(session.api).redemptions(const HistoryQuery());
    expect(history.total, 1);
    final entry = history.items.single;
    expect(entry.id, status.redemptionId);
    expect(entry.restaurant.id, state['restaurantId']);
    expect(entry.branch.id, user['branchId']);
    expect(entry.lunchMenuId, user['menuId']);
    expect(entry.status, 'COMPLETED');

    final usage = (await SubscriptionRepository(session.api).mine()).active!.usage!;
    expect(usage.remaining.today, 0);

    // The Standard plan allows one lunch a day: a second code is refused.
    final branch = (state['branches'] as List).cast<Map<String, dynamic>>().firstWhere((b) => b['id'] == user['branchId']);
    try {
      await QrRepository(session.api).generate(
        branchId: user['branchId'] as String,
        menuId: user['menuId'] as String,
        location: LocationFix(latitude: (branch['latitude'] as num).toDouble(), longitude: (branch['longitude'] as num).toDouble(), accuracyMeters: 10, capturedAt: DateTime.now(), isMocked: false),
      );
      fail('expected a refusal');
    } on ApiException catch (e) {
      expect(e.code, 'DAILY_LIMIT_REACHED');
    }
  }, skip: liveSkip);
}
