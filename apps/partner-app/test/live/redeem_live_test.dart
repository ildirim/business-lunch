/// Live scenario, stage 3 (Scenario D 7–14 and QR fraud checks): cashiers sign in, the wrong
/// branch is refused, codes are verified and confirmed, retries are idempotent, replays are
/// refused and partner history shows the redemptions. Uses the app's own repositories.
library;

import 'dart:convert';
import 'dart:io';

import 'package:business_lunch_partner/core/config/app_config.dart';
import 'package:business_lunch_partner/core/device/device_identity.dart';
import 'package:business_lunch_partner/core/location/location_service.dart';
import 'package:business_lunch_partner/core/network/api_client.dart';
import 'package:business_lunch_partner/core/network/api_exception.dart';
import 'package:business_lunch_partner/core/storage/key_value_store.dart';
import 'package:business_lunch_partner/core/storage/token_storage.dart';
import 'package:business_lunch_partner/core/utils/dates.dart';
import 'package:business_lunch_partner/features/auth/data/auth_repository.dart';
import 'package:business_lunch_partner/features/branches/data/branch_repository.dart';
import 'package:business_lunch_partner/features/history/data/history_repository.dart';
import 'package:business_lunch_partner/features/scanner/data/scan_repository.dart';
import 'package:business_lunch_partner/features/statistics/data/statistics_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final _url = Platform.environment['LIVE_API_URL'];
final _statePath = Platform.environment['LIVE_STATE'];
final String? _skip = _url == null || _statePath == null ? 'Set LIVE_API_URL and LIVE_STATE to run the live scenario' : null;

class Cashier {
  Cashier() {
    tokens = TokenStorage(store);
    api = ApiClient(config: AppConfig(environment: 'development', apiBaseUrl: _url!), tokens: tokens, identity: DeviceIdentity(store));
  }
  final store = InMemoryKeyValueStore();
  late final TokenStorage tokens;
  late final ApiClient api;

  Future<void> signIn(String phone, String password) async {
    final result = await AuthRepository(api).login(login: phone, password: password, deviceId: await DeviceIdentity(store).getOrCreate());
    await tokens.write(SessionTokens(accessToken: result.tokens.accessToken, refreshToken: result.tokens.refreshToken));
  }
}

LocationFix at(Map<String, dynamic> branch) =>
    LocationFix(latitude: (branch['latitude'] as num).toDouble(), longitude: (branch['longitude'] as num).toDouble(), accuracyMeters: 8, capturedAt: DateTime.now(), isMocked: false);

Future<String> refusal(Future<Object?> call) async {
  try {
    await call;
  } on ApiException catch (e) {
    return e.code;
  }
  fail('expected the API to refuse the request');
}

void main() {
  test('cashiers verify and confirm the subscribers\' lunches', () async {
    final state = jsonDecode(File(_statePath!).readAsStringSync()) as Map<String, dynamic>;
    final branches = (state['branches'] as List).cast<Map<String, dynamic>>();
    final staff = (state['staff'] as List).cast<Map<String, dynamic>>();
    final users = (state['users'] as List).cast<Map<String, dynamic>>();
    final password = state['staffPassword'] as String;

    final cashiers = <Cashier>[];
    for (final s in staff) {
      final c = Cashier();
      await c.signIn(s['phone'] as String, password);
      cashiers.add(c);
    }

    // Each cashier sees exactly their own branch.
    for (final (i, c) in cashiers.indexed) {
      final profile = await AuthRepository(c.api).me();
      expect(profile.restaurant.id, state['restaurantId']);
      expect((await BranchRepository(c.api).list()).map((b) => b.id), [branches[i]['id']]);
      expect(await refusal(BranchRepository(c.api).get(branches[1 - i]['id'] as String)), 'BRANCH_NOT_FOUND');
    }

    final scan0 = ScanRepository(cashiers[0].api);
    final scan1 = ScanRepository(cashiers[1].api);
    final userA = users[0];
    final userB = users[1];

    // Fraud checks before the genuine scan: wrong branch, unauthorized branch, forged payload.
    expect(await refusal(scan1.scan(qrPayload: userA['qrPayload'] as String, branchId: branches[1]['id'] as String, scannerLocation: at(branches[1]))), 'QR_BRANCH_MISMATCH');
    expect(await refusal(scan0.scan(qrPayload: userA['qrPayload'] as String, branchId: branches[1]['id'] as String, scannerLocation: at(branches[1]))), 'BRANCH_NOT_AUTHORIZED');
    final parts = (userA['qrPayload'] as String).split('.');
    expect(await refusal(scan0.scan(qrPayload: '${parts[0]}.${parts[1]}.${parts[2].split('').reversed.join()}', branchId: branches[0]['id'] as String, scannerLocation: at(branches[0]))), 'QR_INVALID');

    final redemptionIds = <String>[];
    final redeemedMenus = <String>[];
    for (final (user, repo, branchIndex) in [(userA, scan0, 0), (userB, scan1, 1)]) {
      final branch = branches[branchIndex];
      final verified = await repo.scan(qrPayload: user['qrPayload'] as String, branchId: branch['id'] as String, scannerLocation: at(branch));
      expect(verified.status, 'VERIFIED');
      expect(verified.branch.id, branch['id']);
      expect(verified.menu.id, user['menuId']);
      expect(verified.menu.items.map((i) => i.name), ['Lentil soup', 'Chicken plov', 'Shepherd salad']);
      expect(verified.customer.displayName, matches(RegExp(r'^QA [0-9]\.$')));
      expect(verified.restaurant.id, state['restaurantId']);

      // A second scan of the held code is refused while it awaits confirmation.
      expect(await refusal(repo.scan(qrPayload: user['qrPayload'] as String, branchId: branch['id'] as String, scannerLocation: at(branch))), 'QR_ALREADY_SCANNED');

      final confirmed = await repo.confirm(verified.verificationId);
      expect(confirmed.status, 'REDEEMED');
      expect(confirmed.replayed, isFalse);
      final menu = (state['menus'] as List).cast<Map<String, dynamic>>().firstWhere((m) => m['id'] == user['menuId']);
      expect(double.parse(confirmed.redemption.restaurantPayoutAmountSnapshot), double.parse(menu['payout'] as String));

      // Retrying the confirmation (lost response) returns the same redemption; replaying the code fails.
      final replay = await repo.confirm(verified.verificationId);
      expect(replay.replayed, isTrue);
      expect(replay.redemption.id, confirmed.redemption.id);
      expect(await refusal(repo.scan(qrPayload: user['qrPayload'] as String, branchId: branch['id'] as String, scannerLocation: at(branch))), 'QR_ALREADY_USED');

      redemptionIds.add(confirmed.redemption.id);
      redeemedMenus.add(user['menuId'] as String);
    }

    // Partner history and dashboard figures.
    final today = DateRange.today(DateTime.now());
    final history = await HistoryRepository(cashiers[0].api).list(HistoryQuery(branchId: branches[0]['id'] as String, range: today));
    expect(history.items.map((r) => r.id), [redemptionIds[0]]);
    expect(history.items.single.staff, isNotNull);
    final activity = await StatisticsRepository(cashiers[0].api).activity(branchId: branches[0]['id'] as String, range: today);
    expect(activity.scans.verified, 1);
    expect(activity.scans.confirmed, 1);
    expect(activity.scans.rejected, greaterThanOrEqualTo(3));
    expect(activity.pendingConfirmations, 0);
    // Cashiers have no access to statistics or payouts.
    expect(await refusal(StatisticsRepository(cashiers[0].api).redemptions(branchId: branches[0]['id'] as String, range: today)), 'MISSING_PERMISSION');

    state['redemptionIds'] = redemptionIds;
    state['redeemedMenuIds'] = redeemedMenus;
    File(_statePath!).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(state));
  }, skip: _skip);
}
