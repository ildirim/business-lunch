// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HistoryRestaurant _$HistoryRestaurantFromJson(Map<String, dynamic> json) =>
    _HistoryRestaurant(id: json['id'] as String, name: json['name'] as String, logoUrl: json['logoUrl'] as String?);

Map<String, dynamic> _$HistoryRestaurantToJson(_HistoryRestaurant instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'logoUrl': instance.logoUrl,
};

_HistoryBranch _$HistoryBranchFromJson(Map<String, dynamic> json) =>
    _HistoryBranch(id: json['id'] as String, name: json['name'] as String, addressLine: json['addressLine'] as String?, city: json['city'] as String?);

Map<String, dynamic> _$HistoryBranchToJson(_HistoryBranch instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'addressLine': instance.addressLine,
  'city': instance.city,
};

_Redemption _$RedemptionFromJson(Map<String, dynamic> json) => _Redemption(
  id: json['id'] as String,
  transactionReference: json['transactionReference'] as String,
  status: json['status'] as String,
  redemptionDate: DateTime.parse(json['redemptionDate'] as String),
  redeemedAt: DateTime.parse(json['redeemedAt'] as String),
  menuNameSnapshot: json['menuNameSnapshot'] as String,
  regularPriceSnapshot: json['regularPriceSnapshot'] as String,
  currency: json['currency'] as String,
  lunchMenuId: json['lunchMenuId'] as String?,
  restaurant: HistoryRestaurant.fromJson(json['restaurant'] as Map<String, dynamic>),
  branch: HistoryBranch.fromJson(json['branch'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RedemptionToJson(_Redemption instance) => <String, dynamic>{
  'id': instance.id,
  'transactionReference': instance.transactionReference,
  'status': instance.status,
  'redemptionDate': instance.redemptionDate.toIso8601String(),
  'redeemedAt': instance.redeemedAt.toIso8601String(),
  'menuNameSnapshot': instance.menuNameSnapshot,
  'regularPriceSnapshot': instance.regularPriceSnapshot,
  'currency': instance.currency,
  'lunchMenuId': instance.lunchMenuId,
  'restaurant': instance.restaurant,
  'branch': instance.branch,
};
