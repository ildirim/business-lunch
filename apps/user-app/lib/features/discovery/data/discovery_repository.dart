import '../../../core/maps/geo_point.dart';
import '../../../core/network/api_client.dart';
import 'discovery_models.dart';

enum RestaurantSort { distance, name }

/// Search parameters for `GET /restaurants`.
class RestaurantQuery {
  const RestaurantQuery({
    this.origin,
    this.radiusKm = 5,
    this.search,
    this.city,
    this.bounds,
    this.eligibleOnly = false,
    this.availableNow = false,
    this.sort,
    this.page = 1,
    this.pageSize = 20,
  });

  final GeoPoint? origin;
  final double radiusKm;
  final String? search;
  final String? city;

  /// Selected map area: south-west and north-east corners.
  final (GeoPoint, GeoPoint)? bounds;
  final bool eligibleOnly;
  final bool availableNow;
  final RestaurantSort? sort;
  final int page;
  final int pageSize;

  RestaurantQuery copyWith({
    GeoPoint? origin,
    bool clearOrigin = false,
    double? radiusKm,
    String? search,
    String? city,
    (GeoPoint, GeoPoint)? bounds,
    bool clearBounds = false,
    bool? eligibleOnly,
    bool? availableNow,
    RestaurantSort? sort,
    int? page,
  }) => RestaurantQuery(
    origin: clearOrigin ? null : origin ?? this.origin,
    radiusKm: radiusKm ?? this.radiusKm,
    search: search ?? this.search,
    city: city ?? this.city,
    bounds: clearBounds ? null : bounds ?? this.bounds,
    eligibleOnly: eligibleOnly ?? this.eligibleOnly,
    availableNow: availableNow ?? this.availableNow,
    sort: sort ?? this.sort,
    page: page ?? this.page,
    pageSize: pageSize,
  );

  Map<String, dynamic> toQuery() {
    // Distance filtering needs an origin; an explicit map area replaces the radius.
    final useOrigin = origin != null && bounds == null;
    final effectiveSort = sort ?? (useOrigin ? RestaurantSort.distance : RestaurantSort.name);
    return {
      if (useOrigin) ...{'latitude': origin!.latitude, 'longitude': origin!.longitude, 'radiusKm': radiusKm},
      if (bounds != null) ...{
        'minLatitude': bounds!.$1.latitude,
        'minLongitude': bounds!.$1.longitude,
        'maxLatitude': bounds!.$2.latitude,
        'maxLongitude': bounds!.$2.longitude,
      },
      'search': search?.trim(),
      'city': city?.trim(),
      'eligibleOnly': eligibleOnly ? true : null,
      'availableNow': availableNow ? true : null,
      'sortBy': effectiveSort == RestaurantSort.distance && !useOrigin ? 'name' : effectiveSort.name,
      'sortOrder': 'asc',
      'page': page,
      'pageSize': pageSize,
    };
  }
}

class DiscoveryRepository {
  DiscoveryRepository(this._api);
  final ApiClient _api;

  Map<String, dynamic>? _origin(GeoPoint? origin) => origin == null ? null : {'latitude': origin.latitude, 'longitude': origin.longitude};

  Future<RestaurantSearchResult> search(RestaurantQuery query) =>
      _api.get('/restaurants', query: query.toQuery(), decode: (j) => RestaurantSearchResult.fromJson(asMap(j)));

  Future<RestaurantDetail> restaurant(String id, {GeoPoint? origin}) =>
      _api.get('/restaurants/$id', query: _origin(origin), decode: (j) => RestaurantDetail.fromJson(asMap(j)));

  Future<BranchDetail> branch(String id, {GeoPoint? origin}) =>
      _api.get('/branches/$id', query: _origin(origin), decode: (j) => BranchDetail.fromJson(asMap(j)));

  Future<BranchMenus> branchMenus(String branchId, {bool eligibleOnly = false, bool availableNow = false}) => _api.get(
    '/branches/$branchId/menus',
    query: {'eligibleOnly': eligibleOnly ? true : null, 'availableNow': availableNow ? true : null},
    decode: (j) => BranchMenus.fromJson(asMap(j)),
  );

  Future<MenuView> menu(String id) => _api.get('/menus/$id', decode: (j) => MenuView.fromJson(asMap(j)));
}
