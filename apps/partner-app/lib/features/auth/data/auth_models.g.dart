// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RestaurantRef _$RestaurantRefFromJson(Map<String, dynamic> json) =>
    _RestaurantRef(id: json['id'] as String, name: json['name'] as String, logoUrl: json['logoUrl'] as String?);

Map<String, dynamic> _$RestaurantRefToJson(_RestaurantRef instance) => <String, dynamic>{'id': instance.id, 'name': instance.name, 'logoUrl': instance.logoUrl};

_AssignedBranch _$AssignedBranchFromJson(Map<String, dynamic> json) => _AssignedBranch(
  id: json['id'] as String,
  name: json['name'] as String,
  addressLine: json['addressLine'] as String?,
  city: json['city'] as String?,
  status: json['status'] as String?,
);

Map<String, dynamic> _$AssignedBranchToJson(_AssignedBranch instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'addressLine': instance.addressLine,
  'city': instance.city,
  'status': instance.status,
};

_StaffProfile _$StaffProfileFromJson(Map<String, dynamic> json) => _StaffProfile(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  phone: json['phone'] as String,
  email: json['email'] as String?,
  role: json['role'] as String,
  restaurant: RestaurantRef.fromJson(json['restaurant'] as Map<String, dynamic>),
  branches: (json['branches'] as List<dynamic>?)?.map((e) => AssignedBranch.fromJson(e as Map<String, dynamic>)).toList() ?? const <AssignedBranch>[],
  permissions: (json['permissions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const <String>[],
);

Map<String, dynamic> _$StaffProfileToJson(_StaffProfile instance) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'phone': instance.phone,
  'email': instance.email,
  'role': instance.role,
  'restaurant': instance.restaurant,
  'branches': instance.branches,
  'permissions': instance.permissions,
};

_TokenPair _$TokenPairFromJson(Map<String, dynamic> json) =>
    _TokenPair(accessToken: json['accessToken'] as String, refreshToken: json['refreshToken'] as String);

Map<String, dynamic> _$TokenPairToJson(_TokenPair instance) => <String, dynamic>{'accessToken': instance.accessToken, 'refreshToken': instance.refreshToken};

_StaffLogin _$StaffLoginFromJson(Map<String, dynamic> json) =>
    _StaffLogin(tokens: TokenPair.fromJson(json['tokens'] as Map<String, dynamic>), staff: StaffProfile.fromJson(json['staff'] as Map<String, dynamic>));

Map<String, dynamic> _$StaffLoginToJson(_StaffLogin instance) => <String, dynamic>{'tokens': instance.tokens, 'staff': instance.staff};
