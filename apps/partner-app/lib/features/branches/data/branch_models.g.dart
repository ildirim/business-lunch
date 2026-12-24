// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OpeningHours _$OpeningHoursFromJson(Map<String, dynamic> json) =>
    _OpeningHours(day: (json['day'] as num).toInt(), open: json['open'] as String, close: json['close'] as String);

Map<String, dynamic> _$OpeningHoursToJson(_OpeningHours instance) => <String, dynamic>{'day': instance.day, 'open': instance.open, 'close': instance.close};

_Branch _$BranchFromJson(Map<String, dynamic> json) => _Branch(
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
  status: json['status'] as String? ?? 'ACTIVE',
);

Map<String, dynamic> _$BranchToJson(_Branch instance) => <String, dynamic>{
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
  'status': instance.status,
};

_MenuItemView _$MenuItemViewFromJson(Map<String, dynamic> json) => _MenuItemView(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$MenuItemViewToJson(_MenuItemView instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'displayOrder': instance.displayOrder,
};

_MenuAvailability _$MenuAvailabilityFromJson(Map<String, dynamic> json) => _MenuAvailability(
  availableNow: json['availableNow'] as bool,
  reasons: (json['reasons'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
  branchLocalTime: json['branchLocalTime'] as String?,
);

Map<String, dynamic> _$MenuAvailabilityToJson(_MenuAvailability instance) => <String, dynamic>{
  'availableNow': instance.availableNow,
  'reasons': instance.reasons,
  'branchLocalTime': instance.branchLocalTime,
};

_BranchMenu _$BranchMenuFromJson(Map<String, dynamic> json) => _BranchMenu(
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
  status: json['status'] as String,
  items: (json['items'] as List<dynamic>?)?.map((e) => MenuItemView.fromJson(e as Map<String, dynamic>)).toList() ?? const <MenuItemView>[],
  availability: MenuAvailability.fromJson(json['availability'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BranchMenuToJson(_BranchMenu instance) => <String, dynamic>{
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
  'status': instance.status,
  'items': instance.items,
  'availability': instance.availability,
};
