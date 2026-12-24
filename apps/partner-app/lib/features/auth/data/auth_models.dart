import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_models.freezed.dart';
part 'auth_models.g.dart';

@freezed
abstract class RestaurantRef with _$RestaurantRef {
  const factory RestaurantRef({required String id, required String name, String? logoUrl}) = _RestaurantRef;
  factory RestaurantRef.fromJson(Map<String, dynamic> json) => _$RestaurantRefFromJson(json);
}

@freezed
abstract class AssignedBranch with _$AssignedBranch {
  const factory AssignedBranch({required String id, required String name, String? addressLine, String? city, String? status}) = _AssignedBranch;
  factory AssignedBranch.fromJson(Map<String, dynamic> json) => _$AssignedBranchFromJson(json);
}

/// Staff roles and the permission codes the API grants them.
abstract final class StaffPermissions {
  static const redeem = 'redemptions:create';
  static const readRedemptions = 'redemptions:read';
  static const readMenus = 'menus:read';
  static const readReports = 'reports:read';
  static const readStaff = 'staff:read';
  static const operateBranch = 'branches:operate';
}

@freezed
abstract class StaffProfile with _$StaffProfile {
  const StaffProfile._();
  const factory StaffProfile({
    required String id,
    required String fullName,
    required String phone,
    String? email,
    required String role,
    required RestaurantRef restaurant,
    @Default(<AssignedBranch>[]) List<AssignedBranch> branches,
    @Default(<String>[]) List<String> permissions,
  }) = _StaffProfile;
  factory StaffProfile.fromJson(Map<String, dynamic> json) => _$StaffProfileFromJson(json);

  bool can(String permission) => permissions.contains(permission);
}

@freezed
abstract class TokenPair with _$TokenPair {
  const factory TokenPair({required String accessToken, required String refreshToken}) = _TokenPair;
  factory TokenPair.fromJson(Map<String, dynamic> json) => _$TokenPairFromJson(json);
}

@freezed
abstract class StaffLogin with _$StaffLogin {
  const factory StaffLogin({required TokenPair tokens, required StaffProfile staff}) = _StaffLogin;
  factory StaffLogin.fromJson(Map<String, dynamic> json) => _$StaffLoginFromJson(json);
}
