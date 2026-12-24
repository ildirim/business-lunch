import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/paged.dart';
import '../../../core/providers.dart';
import '../../discovery/data/discovery_repository.dart';
import '../data/history_models.dart';
import '../data/history_repository.dart';

class HistoryFiltersController extends Notifier<HistoryQuery> {
  @override
  HistoryQuery build() => const HistoryQuery();

  void setDates(DateTime? from, DateTime? to) => state = HistoryQuery(from: from, to: to, restaurantId: state.restaurantId);

  void setRestaurant(String? id) => state = HistoryQuery(from: state.from, to: state.to, restaurantId: id);

  void clear() => state = const HistoryQuery();
}

final historyFiltersProvider = NotifierProvider<HistoryFiltersController, HistoryQuery>(HistoryFiltersController.new);

class HistoryController extends AsyncNotifier<Paged<Redemption>> {
  static const pageSize = 20;
  late HistoryQuery _query;

  @override
  Future<Paged<Redemption>> build() async {
    _query = ref.watch(historyFiltersProvider);
    return Paged.first(await ref.read(historyRepositoryProvider).redemptions(_query, pageSize: pageSize));
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true, clearError: true));
    try {
      state = AsyncData(current.append(await ref.read(historyRepositoryProvider).redemptions(_query, page: current.page + 1, pageSize: pageSize)));
    } catch (error) {
      state = AsyncData(current.copyWith(loadingMore: false, moreError: error));
    }
  }
}

final historyProvider = AsyncNotifierProvider<HistoryController, Paged<Redemption>>(HistoryController.new);

/// Restaurants the user can filter history by (the catalogue, alphabetically).
final historyRestaurantOptionsProvider = FutureProvider.autoDispose<List<HistoryRestaurant>>((ref) async {
  final page = await ref.read(discoveryRepositoryProvider).search(const RestaurantQuery(sort: RestaurantSort.name, pageSize: 100));
  return [for (final r in page.page.items) HistoryRestaurant(id: r.id, name: r.name, logoUrl: r.logoUrl)];
});
