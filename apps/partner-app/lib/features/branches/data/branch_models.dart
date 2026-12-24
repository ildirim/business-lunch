import 'package:freezed_annotation/freezed_annotation.dart';

part 'branch_models.freezed.dart';
part 'branch_models.g.dart';

@freezed
abstract class OpeningHours with _$OpeningHours {
  const factory OpeningHours({required int day, required String open, required String close}) = _OpeningHours;
  factory OpeningHours.fromJson(Map<String, dynamic> json) => _$OpeningHoursFromJson(json);
}

@freezed
abstract class Branch with _$Branch {
  const factory Branch({
    required String id,
    required String restaurantId,
    required String name,
    required String addressLine,
    required String city,
    String? district,
    required double latitude,
    required double longitude,
    String? phone,
    required String timezone,
    @Default(<OpeningHours>[]) List<OpeningHours> openingHours,
    required bool isLunchAvailable,
    required String lunchStartTime,
    required String lunchEndTime,
    @Default('ACTIVE') String status,
  }) = _Branch;
  factory Branch.fromJson(Map<String, dynamic> json) => _$BranchFromJson(json);
}

@freezed
abstract class MenuItemView with _$MenuItemView {
  const factory MenuItemView({required String id, required String name, String? description, @Default(0) int displayOrder}) = _MenuItemView;
  factory MenuItemView.fromJson(Map<String, dynamic> json) => _$MenuItemViewFromJson(json);
}

@freezed
abstract class MenuAvailability with _$MenuAvailability {
  const factory MenuAvailability({required bool availableNow, @Default(<String>[]) List<String> reasons, String? branchLocalTime}) = _MenuAvailability;
  factory MenuAvailability.fromJson(Map<String, dynamic> json) => _$MenuAvailabilityFromJson(json);
}

/// A branch menu as staff see it: read-only (prices and plan eligibility are managed by admins).
@freezed
abstract class BranchMenu with _$BranchMenu {
  const factory BranchMenu({
    required String id,
    required String branchId,
    required String name,
    String? description,
    String? imageUrl,
    required String regularPrice,
    required String currency,
    @Default(<int>[]) List<int> availableDays,
    required String startTime,
    required String endTime,
    required String status,
    @Default(<MenuItemView>[]) List<MenuItemView> items,
    required MenuAvailability availability,
  }) = _BranchMenu;
  factory BranchMenu.fromJson(Map<String, dynamic> json) => _$BranchMenuFromJson(json);
}
