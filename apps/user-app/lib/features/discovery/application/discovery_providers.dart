import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/location_service.dart';
import '../../../core/maps/geo_point.dart';
import '../../../core/models/paged.dart';
import '../../../core/providers.dart';
import '../../subscriptions/data/subscription_models.dart';
import '../data/discovery_models.dart';
import '../data/discovery_repository.dart';

/// Best-effort current position for sorting and "near me" (null when location is unavailable).
final currentLocationProvider = FutureProvider<LocationFix?>((ref) => ref.read(locationServiceProvider).approximateFix());

GeoPoint? _point(LocationFix? fix) => fix == null ? null : GeoPoint(fix.latitude, fix.longitude);

final currentPointProvider = Provider<GeoPoint?>((ref) => _point(ref.watch(currentLocationProvider).value));

enum DiscoveryArea { nearMe, city, mapArea }

class DiscoveryFilters {
  const DiscoveryFilters({
    this.area = DiscoveryArea.nearMe,
    this.search = '',
    this.city = '',
    this.bounds,
    this.radiusKm = 5,
    this.eligibleOnly = false,
    this.availableNow = false,
    this.sort,
  });

  final DiscoveryArea area;
  final String search;
  final String city;
  final (GeoPoint, GeoPoint)? bounds;
  final double radiusKm;
  final bool eligibleOnly;
  final bool availableNow;
  final RestaurantSort? sort;

  DiscoveryFilters copyWith({
    DiscoveryArea? area,
    String? search,
    String? city,
    (GeoPoint, GeoPoint)? bounds,
    double? radiusKm,
    bool? eligibleOnly,
    bool? availableNow,
    RestaurantSort? sort,
  }) => DiscoveryFilters(
    area: area ?? this.area,
    search: search ?? this.search,
    city: city ?? this.city,
    bounds: bounds ?? this.bounds,
    radiusKm: radiusKm ?? this.radiusKm,
    eligibleOnly: eligibleOnly ?? this.eligibleOnly,
    availableNow: availableNow ?? this.availableNow,
    sort: sort ?? this.sort,
  );

  RestaurantQuery toQuery(GeoPoint? origin) {
    final base = RestaurantQuery(search: search, eligibleOnly: eligibleOnly, availableNow: availableNow, sort: sort, radiusKm: radiusKm);
    return switch (area) {
      // Without a position "near me" falls back to every restaurant, sorted by name.
      DiscoveryArea.nearMe => base.copyWith(origin: origin),
      DiscoveryArea.city => base.copyWith(city: city, origin: origin, radiusKm: 1000),
      DiscoveryArea.mapArea => base.copyWith(bounds: bounds, origin: origin),
    };
  }
}

class DiscoveryFiltersController extends Notifier<DiscoveryFilters> {
  @override
  DiscoveryFilters build() => const DiscoveryFilters();

  void update(DiscoveryFilters Function(DiscoveryFilters) change) => state = change(state);

  /// Preset used by the home screen's QR action: what can be redeemed right now, nearby.
  void readyForLunch() => state = state.copyWith(area: DiscoveryArea.nearMe, eligibleOnly: true, availableNow: true, sort: RestaurantSort.distance);

  void reset() => state = const DiscoveryFilters();
}

final discoveryFiltersProvider = NotifierProvider<DiscoveryFiltersController, DiscoveryFilters>(DiscoveryFiltersController.new);

class DiscoveryResults {
  const DiscoveryResults({required this.paged, required this.context});
  final Paged<RestaurantSummary> paged;
  final CatalogContext context;
}

class DiscoveryResultsController extends AsyncNotifier<DiscoveryResults> {
  late RestaurantQuery _query;

  @override
  Future<DiscoveryResults> build() async {
    final filters = ref.watch(discoveryFiltersProvider);
    final origin = await ref.watch(currentLocationProvider.future).then(_point, onError: (_) => null);
    _query = filters.toQuery(origin);
    final result = await ref.read(discoveryRepositoryProvider).search(_query);
    return DiscoveryResults(paged: Paged.first(result.page), context: result.context);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.paged.hasMore || current.paged.loadingMore) return;
    state = AsyncData(DiscoveryResults(paged: current.paged.copyWith(loadingMore: true, clearError: true), context: current.context));
    try {
      final next = await ref.read(discoveryRepositoryProvider).search(_query.copyWith(page: current.paged.page + 1));
      state = AsyncData(DiscoveryResults(paged: current.paged.append(next.page), context: next.context));
    } catch (error) {
      state = AsyncData(
        DiscoveryResults(
          paged: current.paged.copyWith(loadingMore: false, moreError: error),
          context: current.context,
        ),
      );
    }
  }
}

final discoveryResultsProvider = AsyncNotifierProvider<DiscoveryResultsController, DiscoveryResults>(DiscoveryResultsController.new);

final restaurantDetailProvider = FutureProvider.autoDispose.family<RestaurantDetail, String>((ref, id) {
  return ref.read(discoveryRepositoryProvider).restaurant(id, origin: ref.read(currentPointProvider));
});

final branchDetailProvider = FutureProvider.autoDispose.family<BranchDetail, String>((ref, id) {
  return ref.read(discoveryRepositoryProvider).branch(id, origin: ref.read(currentPointProvider));
});

/// Menus of a branch with the user's eligibility and live availability (always from the API).
final branchMenusProvider = FutureProvider.autoDispose.family<BranchMenus, String>((ref, branchId) {
  return ref.read(discoveryRepositoryProvider).branchMenus(branchId);
});

final menuDetailProvider = FutureProvider.autoDispose.family<MenuView, String>((ref, id) => ref.read(discoveryRepositoryProvider).menu(id));

/// Plans on sale that include the menu (upgrade options).
final upgradePlansProvider = FutureProvider.autoDispose.family<List<Plan>, String>(
  (ref, menuId) => ref.read(subscriptionRepositoryProvider).plans(menuId: menuId),
);
