import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/dates.dart';
import '../../auth/application/session_controller.dart';
import '../data/statistics_models.dart';

class StatisticsOverview {
  const StatisticsOverview({required this.today, required this.week, required this.month, required this.last30, required this.failures30});
  final RedemptionStatistics today;
  final RedemptionStatistics week;
  final RedemptionStatistics month;

  /// Daily series for the chart.
  final RedemptionStatistics last30;
  final ScanActivity failures30;
}

/// All figures come from the API: `/partner/statistics` (redemptions, payout, popular menus) and
/// `/partner/qr/activity` (failed verifications).
final statisticsOverviewProvider = FutureProvider.autoDispose<StatisticsOverview>((ref) async {
  final branchId = ref.watch(activeBranchIdProvider)!;
  final now = ref.read(clockProvider)();
  final repo = ref.read(statisticsRepositoryProvider);
  final results = await Future.wait([
    repo.redemptions(branchId: branchId, range: DateRange.today(now)),
    repo.redemptions(branchId: branchId, range: DateRange.lastDays(now, 7)),
    repo.redemptions(branchId: branchId, range: DateRange.thisMonth(now)),
    repo.redemptions(branchId: branchId, range: DateRange.lastDays(now, 30)),
  ]);
  final failures = await repo.activity(branchId: branchId, range: DateRange.lastDays(now, 30));
  return StatisticsOverview(today: results[0], week: results[1], month: results[2], last30: results[3], failures30: failures);
});
