import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/models/page.dart';

part 'discovery_models.freezed.dart';
part 'discovery_models.g.dart';

/// The signed-in user's subscription as the catalogue sees it.
@freezed
abstract class CatalogContext with _$CatalogContext {
  const factory CatalogContext({required bool hasActiveSubscription, String? subscriptionId, String? planId, String? planName}) = _CatalogContext;
  factory CatalogContext.fromJson(Map<String, dynamic> json) => _$CatalogContextFromJson(json);
}

@freezed
abstract class NearestBranch with _$NearestBranch {
  const factory NearestBranch({
    required String id,
    required String name,
    required String addressLine,
    required String city,
    String? district,
    required double latitude,
    required double longitude,
    required bool isLunchAvailable,
    required String lunchStartTime,
    required String lunchEndTime,
  }) = _NearestBranch;
  factory NearestBranch.fromJson(Map<String, dynamic> json) => _$NearestBranchFromJson(json);
}

@freezed
abstract class RestaurantSummary with _$RestaurantSummary {
  const factory RestaurantSummary({
    required String id,
    required String name,
    String? description,
    String? logoUrl,
    int? distanceMeters,
    required String nearestBranchId,
    NearestBranch? nearestBranch,
    required int branchCount,
    required bool hasEligibleMenus,
    @Default(0) int eligibleMenuCount,
    @Default(0) int eligibleMenusAvailableNow,
    required bool servingLunchNow,
  }) = _RestaurantSummary;
  factory RestaurantSummary.fromJson(Map<String, dynamic> json) => _$RestaurantSummaryFromJson(json);
}

class RestaurantSearchResult {
  const RestaurantSearchResult({required this.page, required this.context});

  factory RestaurantSearchResult.fromJson(Map<String, dynamic> json) => RestaurantSearchResult(
    page: PageResult.fromJson(json, RestaurantSummary.fromJson),
    context: CatalogContext.fromJson(json['context'] as Map<String, dynamic>),
  );

  final PageResult<RestaurantSummary> page;
  final CatalogContext context;
}

@freezed
abstract class OpeningHours with _$OpeningHours {
  const factory OpeningHours({required int day, required String open, required String close}) = _OpeningHours;
  factory OpeningHours.fromJson(Map<String, dynamic> json) => _$OpeningHoursFromJson(json);
}

@freezed
abstract class BranchSummary with _$BranchSummary {
  const factory BranchSummary({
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
    int? distanceMeters,
  }) = _BranchSummary;
  factory BranchSummary.fromJson(Map<String, dynamic> json) => _$BranchSummaryFromJson(json);
}

@freezed
abstract class RestaurantRef with _$RestaurantRef {
  const factory RestaurantRef({required String id, required String name, String? logoUrl, String? description}) = _RestaurantRef;
  factory RestaurantRef.fromJson(Map<String, dynamic> json) => _$RestaurantRefFromJson(json);
}

@freezed
abstract class RestaurantDetail with _$RestaurantDetail {
  const factory RestaurantDetail({
    required String id,
    required String name,
    String? description,
    String? logoUrl,
    String? contactEmail,
    String? contactPhone,
    String? website,
    @Default(<BranchSummary>[]) List<BranchSummary> branches,
    required CatalogContext context,
  }) = _RestaurantDetail;
  factory RestaurantDetail.fromJson(Map<String, dynamic> json) => _$RestaurantDetailFromJson(json);
}

@freezed
abstract class MenuItemView with _$MenuItemView {
  const factory MenuItemView({required String id, required String name, String? description, String? imageUrl, required int displayOrder}) = _MenuItemView;
  factory MenuItemView.fromJson(Map<String, dynamic> json) => _$MenuItemViewFromJson(json);
}

@freezed
abstract class MenuEligibility with _$MenuEligibility {
  const factory MenuEligibility({required bool eligible, String? reason, String? planName}) = _MenuEligibility;
  factory MenuEligibility.fromJson(Map<String, dynamic> json) => _$MenuEligibilityFromJson(json);
}

@freezed
abstract class MenuAvailability with _$MenuAvailability {
  const factory MenuAvailability({
    required bool availableNow,
    @Default(<String>[]) List<String> reasons,
    required String branchLocalTime,
    required String branchLocalDate,
  }) = _MenuAvailability;
  factory MenuAvailability.fromJson(Map<String, dynamic> json) => _$MenuAvailabilityFromJson(json);
}

/// How a menu relates to the user right now.
enum MenuAccess {
  /// Included in the plan and being served: can be redeemed.
  included,

  /// Included in the plan but not served right now.
  unavailable,

  /// Not included in the user's plan.
  upgradeRequired,

  /// The user has no active subscription.
  subscriptionRequired,
}

@freezed
abstract class MenuView with _$MenuView {
  const MenuView._();
  const factory MenuView({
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
    DateTime? validFrom,
    DateTime? validUntil,
    @Default(<MenuItemView>[]) List<MenuItemView> items,
    required MenuEligibility eligibility,
    required MenuAvailability availability,
    BranchRef? branch,
    RestaurantRef? restaurant,
  }) = _MenuView;
  factory MenuView.fromJson(Map<String, dynamic> json) => _$MenuViewFromJson(json);

  MenuAccess get access {
    if (eligibility.reason == 'NO_ACTIVE_SUBSCRIPTION') return MenuAccess.subscriptionRequired;
    if (!eligibility.eligible) return MenuAccess.upgradeRequired;
    if (!availability.availableNow) return MenuAccess.unavailable;
    return MenuAccess.included;
  }

  /// Only menus that are both in the plan and served right now can be redeemed.
  bool get isRedeemable => access == MenuAccess.included;
}

@freezed
abstract class BranchRef with _$BranchRef {
  const factory BranchRef({required String id, required String name, String? addressLine, String? city}) = _BranchRef;
  factory BranchRef.fromJson(Map<String, dynamic> json) => _$BranchRefFromJson(json);
}

@freezed
abstract class BranchMenus with _$BranchMenus {
  const factory BranchMenus({required CatalogContext context, @Default(<MenuView>[]) List<MenuView> items}) = _BranchMenus;
  factory BranchMenus.fromJson(Map<String, dynamic> json) => _$BranchMenusFromJson(json);
}

@freezed
abstract class BranchDetail with _$BranchDetail {
  const factory BranchDetail({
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
    int? distanceMeters,
    required RestaurantRef restaurant,
    required CatalogContext eligibility,
    @Default(<MenuView>[]) List<MenuView> menus,
  }) = _BranchDetail;
  factory BranchDetail.fromJson(Map<String, dynamic> json) => _$BranchDetailFromJson(json);
}
