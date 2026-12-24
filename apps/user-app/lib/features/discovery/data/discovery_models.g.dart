// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discovery_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CatalogContext _$CatalogContextFromJson(Map<String, dynamic> json) => _CatalogContext(
  hasActiveSubscription: json['hasActiveSubscription'] as bool,
  subscriptionId: json['subscriptionId'] as String?,
  planId: json['planId'] as String?,
  planName: json['planName'] as String?,
);

Map<String, dynamic> _$CatalogContextToJson(_CatalogContext instance) => <String, dynamic>{
  'hasActiveSubscription': instance.hasActiveSubscription,
  'subscriptionId': instance.subscriptionId,
  'planId': instance.planId,
  'planName': instance.planName,
};

_NearestBranch _$NearestBranchFromJson(Map<String, dynamic> json) => _NearestBranch(
  id: json['id'] as String,
  name: json['name'] as String,
  addressLine: json['addressLine'] as String,
  city: json['city'] as String,
  district: json['district'] as String?,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  isLunchAvailable: json['isLunchAvailable'] as bool,
  lunchStartTime: json['lunchStartTime'] as String,
  lunchEndTime: json['lunchEndTime'] as String,
);

Map<String, dynamic> _$NearestBranchToJson(_NearestBranch instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'addressLine': instance.addressLine,
  'city': instance.city,
  'district': instance.district,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'isLunchAvailable': instance.isLunchAvailable,
  'lunchStartTime': instance.lunchStartTime,
  'lunchEndTime': instance.lunchEndTime,
};

_RestaurantSummary _$RestaurantSummaryFromJson(Map<String, dynamic> json) => _RestaurantSummary(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  logoUrl: json['logoUrl'] as String?,
  distanceMeters: (json['distanceMeters'] as num?)?.toInt(),
  nearestBranchId: json['nearestBranchId'] as String,
  nearestBranch: json['nearestBranch'] == null ? null : NearestBranch.fromJson(json['nearestBranch'] as Map<String, dynamic>),
  branchCount: (json['branchCount'] as num).toInt(),
  hasEligibleMenus: json['hasEligibleMenus'] as bool,
  eligibleMenuCount: (json['eligibleMenuCount'] as num?)?.toInt() ?? 0,
  eligibleMenusAvailableNow: (json['eligibleMenusAvailableNow'] as num?)?.toInt() ?? 0,
  servingLunchNow: json['servingLunchNow'] as bool,
);

Map<String, dynamic> _$RestaurantSummaryToJson(_RestaurantSummary instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'logoUrl': instance.logoUrl,
  'distanceMeters': instance.distanceMeters,
  'nearestBranchId': instance.nearestBranchId,
  'nearestBranch': instance.nearestBranch,
  'branchCount': instance.branchCount,
  'hasEligibleMenus': instance.hasEligibleMenus,
  'eligibleMenuCount': instance.eligibleMenuCount,
  'eligibleMenusAvailableNow': instance.eligibleMenusAvailableNow,
  'servingLunchNow': instance.servingLunchNow,
};

_OpeningHours _$OpeningHoursFromJson(Map<String, dynamic> json) =>
    _OpeningHours(day: (json['day'] as num).toInt(), open: json['open'] as String, close: json['close'] as String);

Map<String, dynamic> _$OpeningHoursToJson(_OpeningHours instance) => <String, dynamic>{'day': instance.day, 'open': instance.open, 'close': instance.close};

_BranchSummary _$BranchSummaryFromJson(Map<String, dynamic> json) => _BranchSummary(
  id: json['id'] as String,
  restaurantId: json['restaurantId'] as String,
  name: json['name'] as String,
  addressLine: json['addressLine'] as String,
  city: json['city'] as String,
  district: json['district'] as String?,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  phone: json['phone'] as String?,
  timezone: json['timezone'] as String,
  openingHours: (json['openingHours'] as List<dynamic>?)?.map((e) => OpeningHours.fromJson(e as Map<String, dynamic>)).toList() ?? const <OpeningHours>[],
  isLunchAvailable: json['isLunchAvailable'] as bool,
  lunchStartTime: json['lunchStartTime'] as String,
  lunchEndTime: json['lunchEndTime'] as String,
  distanceMeters: (json['distanceMeters'] as num?)?.toInt(),
);

Map<String, dynamic> _$BranchSummaryToJson(_BranchSummary instance) => <String, dynamic>{
  'id': instance.id,
  'restaurantId': instance.restaurantId,
  'name': instance.name,
  'addressLine': instance.addressLine,
  'city': instance.city,
  'district': instance.district,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'phone': instance.phone,
  'timezone': instance.timezone,
  'openingHours': instance.openingHours,
  'isLunchAvailable': instance.isLunchAvailable,
  'lunchStartTime': instance.lunchStartTime,
  'lunchEndTime': instance.lunchEndTime,
  'distanceMeters': instance.distanceMeters,
};

_RestaurantRef _$RestaurantRefFromJson(Map<String, dynamic> json) =>
    _RestaurantRef(id: json['id'] as String, name: json['name'] as String, logoUrl: json['logoUrl'] as String?, description: json['description'] as String?);

Map<String, dynamic> _$RestaurantRefToJson(_RestaurantRef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'logoUrl': instance.logoUrl,
  'description': instance.description,
};

_RestaurantDetail _$RestaurantDetailFromJson(Map<String, dynamic> json) => _RestaurantDetail(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  logoUrl: json['logoUrl'] as String?,
  contactEmail: json['contactEmail'] as String?,
  contactPhone: json['contactPhone'] as String?,
  website: json['website'] as String?,
  branches: (json['branches'] as List<dynamic>?)?.map((e) => BranchSummary.fromJson(e as Map<String, dynamic>)).toList() ?? const <BranchSummary>[],
  context: CatalogContext.fromJson(json['context'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RestaurantDetailToJson(_RestaurantDetail instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'logoUrl': instance.logoUrl,
  'contactEmail': instance.contactEmail,
  'contactPhone': instance.contactPhone,
  'website': instance.website,
  'branches': instance.branches,
  'context': instance.context,
};

_MenuItemView _$MenuItemViewFromJson(Map<String, dynamic> json) => _MenuItemView(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  imageUrl: json['imageUrl'] as String?,
  displayOrder: (json['displayOrder'] as num).toInt(),
);

Map<String, dynamic> _$MenuItemViewToJson(_MenuItemView instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'imageUrl': instance.imageUrl,
  'displayOrder': instance.displayOrder,
};

_MenuEligibility _$MenuEligibilityFromJson(Map<String, dynamic> json) =>
    _MenuEligibility(eligible: json['eligible'] as bool, reason: json['reason'] as String?, planName: json['planName'] as String?);

Map<String, dynamic> _$MenuEligibilityToJson(_MenuEligibility instance) => <String, dynamic>{
  'eligible': instance.eligible,
  'reason': instance.reason,
  'planName': instance.planName,
};

_MenuAvailability _$MenuAvailabilityFromJson(Map<String, dynamic> json) => _MenuAvailability(
  availableNow: json['availableNow'] as bool,
  reasons: (json['reasons'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  branchLocalTime: json['branchLocalTime'] as String,
  branchLocalDate: json['branchLocalDate'] as String,
);

Map<String, dynamic> _$MenuAvailabilityToJson(_MenuAvailability instance) => <String, dynamic>{
  'availableNow': instance.availableNow,
  'reasons': instance.reasons,
  'branchLocalTime': instance.branchLocalTime,
  'branchLocalDate': instance.branchLocalDate,
};

_MenuView _$MenuViewFromJson(Map<String, dynamic> json) => _MenuView(
  id: json['id'] as String,
  branchId: json['branchId'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  imageUrl: json['imageUrl'] as String?,
  regularPrice: json['regularPrice'] as String,
  currency: json['currency'] as String,
  availableDays: (json['availableDays'] as List<dynamic>?)?.map((e) => (e as num).toInt()).toList() ?? const <int>[],
  startTime: json['startTime'] as String,
  endTime: json['endTime'] as String,
  validFrom: json['validFrom'] == null ? null : DateTime.parse(json['validFrom'] as String),
  validUntil: json['validUntil'] == null ? null : DateTime.parse(json['validUntil'] as String),
  items: (json['items'] as List<dynamic>?)?.map((e) => MenuItemView.fromJson(e as Map<String, dynamic>)).toList() ?? const <MenuItemView>[],
  eligibility: MenuEligibility.fromJson(json['eligibility'] as Map<String, dynamic>),
  availability: MenuAvailability.fromJson(json['availability'] as Map<String, dynamic>),
  branch: json['branch'] == null ? null : BranchRef.fromJson(json['branch'] as Map<String, dynamic>),
  restaurant: json['restaurant'] == null ? null : RestaurantRef.fromJson(json['restaurant'] as Map<String, dynamic>),
);

Map<String, dynamic> _$MenuViewToJson(_MenuView instance) => <String, dynamic>{
  'id': instance.id,
  'branchId': instance.branchId,
  'name': instance.name,
  'description': instance.description,
  'imageUrl': instance.imageUrl,
  'regularPrice': instance.regularPrice,
  'currency': instance.currency,
  'availableDays': instance.availableDays,
  'startTime': instance.startTime,
  'endTime': instance.endTime,
  'validFrom': instance.validFrom?.toIso8601String(),
  'validUntil': instance.validUntil?.toIso8601String(),
  'items': instance.items,
  'eligibility': instance.eligibility,
  'availability': instance.availability,
  'branch': instance.branch,
  'restaurant': instance.restaurant,
};

_BranchRef _$BranchRefFromJson(Map<String, dynamic> json) =>
    _BranchRef(id: json['id'] as String, name: json['name'] as String, addressLine: json['addressLine'] as String?, city: json['city'] as String?);

Map<String, dynamic> _$BranchRefToJson(_BranchRef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'addressLine': instance.addressLine,
  'city': instance.city,
};

_BranchMenus _$BranchMenusFromJson(Map<String, dynamic> json) => _BranchMenus(
  context: CatalogContext.fromJson(json['context'] as Map<String, dynamic>),
  items: (json['items'] as List<dynamic>?)?.map((e) => MenuView.fromJson(e as Map<String, dynamic>)).toList() ?? const <MenuView>[],
);

Map<String, dynamic> _$BranchMenusToJson(_BranchMenus instance) => <String, dynamic>{'context': instance.context, 'items': instance.items};

_BranchDetail _$BranchDetailFromJson(Map<String, dynamic> json) => _BranchDetail(
  id: json['id'] as String,
  restaurantId: json['restaurantId'] as String,
  name: json['name'] as String,
  addressLine: json['addressLine'] as String,
  city: json['city'] as String,
  district: json['district'] as String?,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  phone: json['phone'] as String?,
  timezone: json['timezone'] as String,
  openingHours: (json['openingHours'] as List<dynamic>?)?.map((e) => OpeningHours.fromJson(e as Map<String, dynamic>)).toList() ?? const <OpeningHours>[],
  isLunchAvailable: json['isLunchAvailable'] as bool,
  lunchStartTime: json['lunchStartTime'] as String,
  lunchEndTime: json['lunchEndTime'] as String,
  distanceMeters: (json['distanceMeters'] as num?)?.toInt(),
  restaurant: RestaurantRef.fromJson(json['restaurant'] as Map<String, dynamic>),
  eligibility: CatalogContext.fromJson(json['eligibility'] as Map<String, dynamic>),
  menus: (json['menus'] as List<dynamic>?)?.map((e) => MenuView.fromJson(e as Map<String, dynamic>)).toList() ?? const <MenuView>[],
);

Map<String, dynamic> _$BranchDetailToJson(_BranchDetail instance) => <String, dynamic>{
  'id': instance.id,
  'restaurantId': instance.restaurantId,
  'name': instance.name,
  'addressLine': instance.addressLine,
  'city': instance.city,
  'district': instance.district,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'phone': instance.phone,
  'timezone': instance.timezone,
  'openingHours': instance.openingHours,
  'isLunchAvailable': instance.isLunchAvailable,
  'lunchStartTime': instance.lunchStartTime,
  'lunchEndTime': instance.lunchEndTime,
  'distanceMeters': instance.distanceMeters,
  'restaurant': instance.restaurant,
  'eligibility': instance.eligibility,
  'menus': instance.menus,
};
