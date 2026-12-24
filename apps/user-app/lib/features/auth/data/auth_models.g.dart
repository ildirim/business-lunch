// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CompanyRef _$CompanyRefFromJson(Map<String, dynamic> json) => _CompanyRef(id: json['id'] as String, displayName: json['displayName'] as String);

Map<String, dynamic> _$CompanyRefToJson(_CompanyRef instance) => <String, dynamic>{'id': instance.id, 'displayName': instance.displayName};

_EmployeeRef _$EmployeeRefFromJson(Map<String, dynamic> json) => _EmployeeRef(
  id: json['id'] as String,
  status: json['status'] as String,
  allocationType: json['allocationType'] as String?,
  employeeNumber: json['employeeNumber'] as String?,
);

Map<String, dynamic> _$EmployeeRefToJson(_EmployeeRef instance) => <String, dynamic>{
  'id': instance.id,
  'status': instance.status,
  'allocationType': instance.allocationType,
  'employeeNumber': instance.employeeNumber,
};

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  id: json['id'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String,
  fullName: json['fullName'] as String,
  accountType: json['accountType'] as String,
  status: json['status'] as String,
  emailVerifiedAt: json['emailVerifiedAt'] == null ? null : DateTime.parse(json['emailVerifiedAt'] as String),
  phoneVerifiedAt: json['phoneVerifiedAt'] == null ? null : DateTime.parse(json['phoneVerifiedAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  company: json['company'] == null ? null : CompanyRef.fromJson(json['company'] as Map<String, dynamic>),
  companyEmployee: json['companyEmployee'] == null ? null : EmployeeRef.fromJson(json['companyEmployee'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'phone': instance.phone,
  'fullName': instance.fullName,
  'accountType': instance.accountType,
  'status': instance.status,
  'emailVerifiedAt': instance.emailVerifiedAt?.toIso8601String(),
  'phoneVerifiedAt': instance.phoneVerifiedAt?.toIso8601String(),
  'createdAt': instance.createdAt.toIso8601String(),
  'company': instance.company,
  'companyEmployee': instance.companyEmployee,
};

_TokenPair _$TokenPairFromJson(Map<String, dynamic> json) => _TokenPair(
  accessToken: json['accessToken'] as String,
  accessTokenExpiresIn: (json['accessTokenExpiresIn'] as num).toInt(),
  refreshToken: json['refreshToken'] as String,
  refreshTokenExpiresAt: DateTime.parse(json['refreshTokenExpiresAt'] as String),
);

Map<String, dynamic> _$TokenPairToJson(_TokenPair instance) => <String, dynamic>{
  'accessToken': instance.accessToken,
  'accessTokenExpiresIn': instance.accessTokenExpiresIn,
  'refreshToken': instance.refreshToken,
  'refreshTokenExpiresAt': instance.refreshTokenExpiresAt.toIso8601String(),
};

_AuthResult _$AuthResultFromJson(Map<String, dynamic> json) => _AuthResult(
  user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
  tokens: TokenPair.fromJson(json['tokens'] as Map<String, dynamic>),
  deviceBound: json['deviceBound'] as bool,
);

Map<String, dynamic> _$AuthResultToJson(_AuthResult instance) => <String, dynamic>{
  'user': instance.user,
  'tokens': instance.tokens,
  'deviceBound': instance.deviceBound,
};

_RegisteredDevice _$RegisteredDeviceFromJson(Map<String, dynamic> json) => _RegisteredDevice(
  id: json['id'] as String,
  deviceId: json['deviceId'] as String,
  platform: json['platform'] as String,
  model: json['model'] as String?,
  appVersion: json['appVersion'] as String?,
  boundAt: DateTime.parse(json['boundAt'] as String),
  lastSeenAt: json['lastSeenAt'] == null ? null : DateTime.parse(json['lastSeenAt'] as String),
  revokedAt: json['revokedAt'] == null ? null : DateTime.parse(json['revokedAt'] as String),
);

Map<String, dynamic> _$RegisteredDeviceToJson(_RegisteredDevice instance) => <String, dynamic>{
  'id': instance.id,
  'deviceId': instance.deviceId,
  'platform': instance.platform,
  'model': instance.model,
  'appVersion': instance.appVersion,
  'boundAt': instance.boundAt.toIso8601String(),
  'lastSeenAt': instance.lastSeenAt?.toIso8601String(),
  'revokedAt': instance.revokedAt?.toIso8601String(),
};

_DeviceRegistration _$DeviceRegistrationFromJson(Map<String, dynamic> json) =>
    _DeviceRegistration(device: RegisteredDevice.fromJson(json['device'] as Map<String, dynamic>), deviceSecret: json['deviceSecret'] as String);

Map<String, dynamic> _$DeviceRegistrationToJson(_DeviceRegistration instance) => <String, dynamic>{
  'device': instance.device,
  'deviceSecret': instance.deviceSecret,
};
