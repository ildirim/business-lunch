// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scan_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Ref _$RefFromJson(Map<String, dynamic> json) => _Ref(id: json['id'] as String, name: json['name'] as String);

Map<String, dynamic> _$RefToJson(_Ref instance) => <String, dynamic>{'id': instance.id, 'name': instance.name};

_ScannedMenuItem _$ScannedMenuItemFromJson(Map<String, dynamic> json) =>
    _ScannedMenuItem(id: json['id'] as String, name: json['name'] as String, description: json['description'] as String?);

Map<String, dynamic> _$ScannedMenuItemToJson(_ScannedMenuItem instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
};

_ScannedMenu _$ScannedMenuFromJson(Map<String, dynamic> json) => _ScannedMenu(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  regularPrice: json['regularPrice'] as String,
  currency: json['currency'] as String,
  items: (json['items'] as List<dynamic>?)?.map((e) => ScannedMenuItem.fromJson(e as Map<String, dynamic>)).toList() ?? const <ScannedMenuItem>[],
);

Map<String, dynamic> _$ScannedMenuToJson(_ScannedMenu instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'regularPrice': instance.regularPrice,
  'currency': instance.currency,
  'items': instance.items,
};

_Remaining _$RemainingFromJson(Map<String, dynamic> json) =>
    _Remaining(today: (json['today'] as num?)?.toInt(), thisMonth: (json['thisMonth'] as num?)?.toInt(), total: (json['total'] as num?)?.toInt());

Map<String, dynamic> _$RemainingToJson(_Remaining instance) => <String, dynamic>{
  'today': instance.today,
  'thisMonth': instance.thisMonth,
  'total': instance.total,
};

_Customer _$CustomerFromJson(Map<String, dynamic> json) => _Customer(displayName: json['displayName'] as String);

Map<String, dynamic> _$CustomerToJson(_Customer instance) => <String, dynamic>{'displayName': instance.displayName};

_CustomerPlan _$CustomerPlanFromJson(Map<String, dynamic> json) =>
    _CustomerPlan(planName: json['planName'] as String, endsAt: json['endsAt'] == null ? null : DateTime.parse(json['endsAt'] as String));

Map<String, dynamic> _$CustomerPlanToJson(_CustomerPlan instance) => <String, dynamic>{
  'planName': instance.planName,
  'endsAt': instance.endsAt?.toIso8601String(),
};

_ScanVerification _$ScanVerificationFromJson(Map<String, dynamic> json) => _ScanVerification(
  status: json['status'] as String,
  verificationId: json['verificationId'] as String,
  verificationExpiresAt: DateTime.parse(json['verificationExpiresAt'] as String),
  tokenId: json['tokenId'] as String,
  customer: Customer.fromJson(json['customer'] as Map<String, dynamic>),
  restaurant: Ref.fromJson(json['restaurant'] as Map<String, dynamic>),
  branch: Ref.fromJson(json['branch'] as Map<String, dynamic>),
  menu: ScannedMenu.fromJson(json['menu'] as Map<String, dynamic>),
  subscription: CustomerPlan.fromJson(json['subscription'] as Map<String, dynamic>),
  remaining: Remaining.fromJson(json['remaining'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ScanVerificationToJson(_ScanVerification instance) => <String, dynamic>{
  'status': instance.status,
  'verificationId': instance.verificationId,
  'verificationExpiresAt': instance.verificationExpiresAt.toIso8601String(),
  'tokenId': instance.tokenId,
  'customer': instance.customer,
  'restaurant': instance.restaurant,
  'branch': instance.branch,
  'menu': instance.menu,
  'subscription': instance.subscription,
  'remaining': instance.remaining,
};

_RedemptionReceipt _$RedemptionReceiptFromJson(Map<String, dynamic> json) => _RedemptionReceipt(
  id: json['id'] as String,
  transactionReference: json['transactionReference'] as String,
  redeemedAt: DateTime.parse(json['redeemedAt'] as String),
  menuNameSnapshot: json['menuNameSnapshot'] as String,
  restaurantPayoutAmountSnapshot: json['restaurantPayoutAmountSnapshot'] as String,
  currency: json['currency'] as String,
  branch: Ref.fromJson(json['branch'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RedemptionReceiptToJson(_RedemptionReceipt instance) => <String, dynamic>{
  'id': instance.id,
  'transactionReference': instance.transactionReference,
  'redeemedAt': instance.redeemedAt.toIso8601String(),
  'menuNameSnapshot': instance.menuNameSnapshot,
  'restaurantPayoutAmountSnapshot': instance.restaurantPayoutAmountSnapshot,
  'currency': instance.currency,
  'branch': instance.branch,
};

_Confirmation _$ConfirmationFromJson(Map<String, dynamic> json) => _Confirmation(
  status: json['status'] as String,
  redemption: RedemptionReceipt.fromJson(json['redemption'] as Map<String, dynamic>),
  replayed: json['replayed'] as bool? ?? false,
);

Map<String, dynamic> _$ConfirmationToJson(_Confirmation instance) => <String, dynamic>{
  'status': instance.status,
  'redemption': instance.redemption,
  'replayed': instance.replayed,
};
