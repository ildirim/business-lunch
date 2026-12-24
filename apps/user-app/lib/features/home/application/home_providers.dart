import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../discovery/application/discovery_providers.dart';
import '../../discovery/data/discovery_models.dart';
import '../../discovery/data/discovery_repository.dart';
import '../../history/data/history_models.dart';
import '../../history/data/history_repository.dart';

/// Closest restaurants (empty when the position is unknown).
final nearbyRestaurantsProvider = FutureProvider.autoDispose<List<RestaurantSummary>>((ref) async {
  final origin = ref.watch(currentPointProvider);
  if (origin == null) return const [];
  final result = await ref.read(discoveryRepositoryProvider).search(RestaurantQuery(origin: origin, radiusKm: 5, sort: RestaurantSort.distance, pageSize: 10));
  return result.page.items;
});

/// Included in the plan and serving now; `total` answers "can I have lunch now?".
final recommendedRestaurantsProvider = FutureProvider.autoDispose<RestaurantSearchResult>((ref) {
  final origin = ref.watch(currentPointProvider);
  return ref.read(discoveryRepositoryProvider).search(RestaurantQuery(origin: origin, radiusKm: 25, eligibleOnly: true, availableNow: true, pageSize: 10));
});

/// Restaurants of the latest redemptions, most recent first, without duplicates.
final recentRestaurantsProvider = FutureProvider.autoDispose<List<HistoryRestaurant>>((ref) async {
  final page = await ref.read(historyRepositoryProvider).redemptions(const HistoryQuery(), pageSize: 20);
  final seen = <String>{};
  return [
    for (final r in page.items)
      if (seen.add(r.restaurant.id)) r.restaurant,
  ].take(8).toList();
});
