import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/page.dart';
import '../../../core/providers.dart';
import '../../../core/utils/dates.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/auth_models.dart';
import '../../history/data/history_models.dart';
import '../../history/data/history_repository.dart';
import '../../statistics/data/statistics_models.dart';

DateRange _today(Ref ref) => DateRange.today(ref.read(clockProvider)());

String _branch(Ref ref) => ref.watch(activeBranchIdProvider)!;

/// Scan outcomes today and codes awaiting confirmation right now (all staff).
final todayActivityProvider = FutureProvider.autoDispose<ScanActivity>(
  (ref) => ref.read(statisticsRepositoryProvider).activity(branchId: _branch(ref), range: _today(ref)),
);

/// Today's redemption totals and payout (OWNER / MANAGER); null for roles without `reports:read`.
final todayStatisticsProvider = FutureProvider.autoDispose<RedemptionStatistics?>((ref) async {
  final allowed = ref.watch(sessionControllerProvider.select((s) => s.can(StaffPermissions.readReports)));
  if (!allowed) return null;
  return ref.read(statisticsRepositoryProvider).redemptions(branchId: _branch(ref), range: _today(ref));
});

/// Today's completed lunches (from the history endpoint, available to every role).
final todayServedCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final page = await ref.read(historyRepositoryProvider).list(HistoryQuery(branchId: _branch(ref), range: _today(ref), status: 'COMPLETED'), pageSize: 1);
  return page.total;
});

/// The latest redemptions at the branch.
final recentRedemptionsProvider = FutureProvider.autoDispose<PageResult<PartnerRedemption>>(
  (ref) => ref.read(historyRepositoryProvider).list(HistoryQuery(branchId: _branch(ref)), pageSize: 5),
);
