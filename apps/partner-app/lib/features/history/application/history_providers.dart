import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/paged.dart';
import '../../../core/providers.dart';
import '../../../core/utils/dates.dart';
import '../../auth/application/session_controller.dart';
import '../../branches/data/branch_models.dart';
import '../data/history_models.dart';
import '../data/history_repository.dart';

enum PeriodPreset { today, yesterday, last7, last30, custom }

class HistoryFilters {
  const HistoryFilters({this.preset = PeriodPreset.today, this.custom, this.menuId, this.status});
  final PeriodPreset preset;
  final DateRange? custom;
  final String? menuId;
  final String? status;

  DateRange range(DateTime now) => switch (preset) {
    PeriodPreset.today => DateRange.today(now),
    PeriodPreset.yesterday => DateRange.yesterday(now),
    PeriodPreset.last7 => DateRange.lastDays(now, 7),
    PeriodPreset.last30 => DateRange.lastDays(now, 30),
    PeriodPreset.custom => custom ?? DateRange.today(now),
  };
}

class HistoryFiltersController extends Notifier<HistoryFilters> {
  @override
  HistoryFilters build() => const HistoryFilters();

  void setPreset(PeriodPreset preset) => state = HistoryFilters(preset: preset, custom: state.custom, menuId: state.menuId, status: state.status);
  void setCustom(DateRange range) => state = HistoryFilters(preset: PeriodPreset.custom, custom: range, menuId: state.menuId, status: state.status);
  void setMenu(String? menuId) => state = HistoryFilters(preset: state.preset, custom: state.custom, menuId: menuId, status: state.status);
  void setStatus(String? status) => state = HistoryFilters(preset: state.preset, custom: state.custom, menuId: state.menuId, status: status);
}

final historyFiltersProvider = NotifierProvider<HistoryFiltersController, HistoryFilters>(HistoryFiltersController.new);

class HistoryController extends AsyncNotifier<Paged<PartnerRedemption>> {
  static const pageSize = 20;
  late HistoryQuery _query;

  @override
  Future<Paged<PartnerRedemption>> build() async {
    final filters = ref.watch(historyFiltersProvider);
    final branchId = ref.watch(activeBranchIdProvider)!;
    _query = HistoryQuery(branchId: branchId, range: filters.range(ref.read(clockProvider)()), menuId: filters.menuId, status: filters.status);
    return Paged.first(await ref.read(historyRepositoryProvider).list(_query, pageSize: pageSize));
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true, clearError: true));
    try {
      state = AsyncData(current.append(await ref.read(historyRepositoryProvider).list(_query, page: current.page + 1, pageSize: pageSize)));
    } catch (error) {
      state = AsyncData(current.copyWith(loadingMore: false, moreError: error));
    }
  }
}

final historyProvider = AsyncNotifierProvider<HistoryController, Paged<PartnerRedemption>>(HistoryController.new);

/// Menus of the active branch (history filter, menu screen).
final branchMenusProvider = FutureProvider.autoDispose<List<BranchMenu>>((ref) => ref.read(branchRepositoryProvider).menus(ref.watch(activeBranchIdProvider)!));
