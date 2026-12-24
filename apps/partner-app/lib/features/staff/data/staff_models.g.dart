// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StaffMember _$StaffMemberFromJson(Map<String, dynamic> json) => _StaffMember(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  phone: json['phone'] as String,
  email: json['email'] as String?,
  role: json['role'] as String,
  status: json['status'] as String,
  lastLoginAt: json['lastLoginAt'] == null ? null : DateTime.parse(json['lastLoginAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  branches: (json['branches'] as List<dynamic>?)?.map((e) => Ref.fromJson(e as Map<String, dynamic>)).toList() ?? const <Ref>[],
);

Map<String, dynamic> _$StaffMemberToJson(_StaffMember instance) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'phone': instance.phone,
  'email': instance.email,
  'role': instance.role,
  'status': instance.status,
  'lastLoginAt': instance.lastLoginAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'branches': instance.branches,
};
