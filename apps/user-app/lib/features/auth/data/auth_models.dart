import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

@freezed
abstract class CompanyRef with _$CompanyRef {
  const factory CompanyRef({required String id, required String displayName}) = _CompanyRef;
  factory CompanyRef.fromJson(Map<String, dynamic> json) => _$CompanyRefFromJson(json);
}

@freezed
abstract class EmployeeRef with _$EmployeeRef {
  const factory EmployeeRef({required String id, required String status, String? allocationType, String? employeeNumber}) = _EmployeeRef;
  factory EmployeeRef.fromJson(Map<String, dynamic> json) => _$EmployeeRefFromJson(json);
}

@freezed
abstract class UserProfile with _$UserProfile {
  const UserProfile._();
  const factory UserProfile({
    required String id,
    required String email,
    required String phone,
    required String fullName,
    required String accountType,
    required String status,
    DateTime? emailVerifiedAt,
    DateTime? phoneVerifiedAt,
    required DateTime createdAt,
    CompanyRef? company,
    EmployeeRef? companyEmployee,
  }) = _UserProfile;
  factory UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);

  bool get isB2B => accountType == 'B2B';
}

@freezed
abstract class TokenPair with _$TokenPair {
  const factory TokenPair({
    required String accessToken,
    required int accessTokenExpiresIn,
    required String refreshToken,
    required DateTime refreshTokenExpiresAt,
  }) = _TokenPair;
  factory TokenPair.fromJson(Map<String, dynamic> json) => _$TokenPairFromJson(json);
}

@freezed
abstract class AuthResult with _$AuthResult {
  const factory AuthResult({required UserProfile user, required TokenPair tokens, required bool deviceBound}) = _AuthResult;
  factory AuthResult.fromJson(Map<String, dynamic> json) => _$AuthResultFromJson(json);
}

@freezed
abstract class RegisteredDevice with _$RegisteredDevice {
  const factory RegisteredDevice({
    required String id,
    required String deviceId,
    required String platform,
    String? model,
    String? appVersion,
    required DateTime boundAt,
    DateTime? lastSeenAt,
    DateTime? revokedAt,
  }) = _RegisteredDevice;
  factory RegisteredDevice.fromJson(Map<String, dynamic> json) => _$RegisteredDeviceFromJson(json);
}

@freezed
abstract class DeviceRegistration with _$DeviceRegistration {
  const factory DeviceRegistration({required RegisteredDevice device, required String deviceSecret}) = _DeviceRegistration;
  factory DeviceRegistration.fromJson(Map<String, dynamic> json) => _$DeviceRegistrationFromJson(json);
}
