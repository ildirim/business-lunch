// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StaffRef _$StaffRefFromJson(Map<String, dynamic> json) => _StaffRef(id: json['id'] as String, fullName: json['fullName'] as String);

Map<String, dynamic> _$StaffRefToJson(_StaffRef instance) => <String, dynamic>{'id': instance.id, 'fullName': instance.fullName};

_PartnerRedemption _$PartnerRedemptionFromJson(Map<String, dynamic> json) => _PartnerRedemption(
  id: json['id'] as String,
  transactionReference: json['transactionReference'] as String,
  status: json['status'] as String,
  redemptionDate: DateTime.parse(json['redemptionDate'] as String),
  redeemedAt: DateTime.parse(json['redeemedAt'] as String),
  restaurantPayoutAmountSnapshot: json['restaurantPayoutAmountSnapshot'] as String,
  currency: json['currency'] as String,
  menuNameSnapshot: json['menuNameSnapshot'] as String,
  lunchMenuId: json['lunchMenuId'] as String?,
  cancellationReason: json['cancellationReason'] as String?,
  branch: Ref.fromJson(json['branch'] as Map<String, dynamic>),
  user: json['user'] == null ? null : Customer.fromJson(json['user'] as Map<String, dynamic>),
  staff: json['staff'] == null ? null : StaffRef.fromJson(json['staff'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PartnerRedemptionToJson(_PartnerRedemption instance) => <String, dynamic>{
  'id': instance.id,
  'transactionReference': instance.transactionReference,
  'status': instance.status,
  'redemptionDate': instance.redemptionDate.toIso8601String(),
  'redeemedAt': instance.redeemedAt.toIso8601String(),
  'restaurantPayoutAmountSnapshot': instance.restaurantPayoutAmountSnapshot,
  'currency': instance.currency,
  'menuNameSnapshot': instance.menuNameSnapshot,
  'lunchMenuId': instance.lunchMenuId,
  'cancellationReason': instance.cancellationReason,
  'branch': instance.branch,
  'user': instance.user,
  'staff': instance.staff,
};
