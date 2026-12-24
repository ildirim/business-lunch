import 'package:freezed_annotation/freezed_annotation.dart';

part 'scan_models.freezed.dart';
part 'scan_models.g.dart';

@freezed
abstract class Ref with _$Ref {
  const factory Ref({required String id, required String name}) = _Ref;
  factory Ref.fromJson(Map<String, dynamic> json) => _$RefFromJson(json);
}

@freezed
abstract class ScannedMenuItem with _$ScannedMenuItem {
  const factory ScannedMenuItem({required String id, required String name, String? description}) = _ScannedMenuItem;
  factory ScannedMenuItem.fromJson(Map<String, dynamic> json) => _$ScannedMenuItemFromJson(json);
}

@freezed
abstract class ScannedMenu with _$ScannedMenu {
  const factory ScannedMenu({
    required String id,
    required String name,
    String? description,
    required String regularPrice,
    required String currency,
    @Default(<ScannedMenuItem>[]) List<ScannedMenuItem> items,
  }) = _ScannedMenu;
  factory ScannedMenu.fromJson(Map<String, dynamic> json) => _$ScannedMenuFromJson(json);
}

@freezed
abstract class Remaining with _$Remaining {
  const factory Remaining({int? today, int? thisMonth, int? total}) = _Remaining;
  factory Remaining.fromJson(Map<String, dynamic> json) => _$RemainingFromJson(json);
}

@freezed
abstract class Customer with _$Customer {
  const factory Customer({required String displayName}) = _Customer;
  factory Customer.fromJson(Map<String, dynamic> json) => _$CustomerFromJson(json);
}

@freezed
abstract class CustomerPlan with _$CustomerPlan {
  const factory CustomerPlan({required String planName, DateTime? endsAt}) = _CustomerPlan;
  factory CustomerPlan.fromJson(Map<String, dynamic> json) => _$CustomerPlanFromJson(json);
}

/// `POST /partner/qr/scan` result: everything the server verified, held for confirmation.
@freezed
abstract class ScanVerification with _$ScanVerification {
  const factory ScanVerification({
    required String status,
    required String verificationId,
    required DateTime verificationExpiresAt,
    required String tokenId,
    required Customer customer,
    required Ref restaurant,
    required Ref branch,
    required ScannedMenu menu,
    required CustomerPlan subscription,
    required Remaining remaining,
  }) = _ScanVerification;
  factory ScanVerification.fromJson(Map<String, dynamic> json) => _$ScanVerificationFromJson(json);
}

@freezed
abstract class RedemptionReceipt with _$RedemptionReceipt {
  const factory RedemptionReceipt({
    required String id,
    required String transactionReference,
    required DateTime redeemedAt,
    required String menuNameSnapshot,
    required String restaurantPayoutAmountSnapshot,
    required String currency,
    required Ref branch,
  }) = _RedemptionReceipt;
  factory RedemptionReceipt.fromJson(Map<String, dynamic> json) => _$RedemptionReceiptFromJson(json);
}

/// `POST /partner/qr/confirm` result. `replayed` is true when a retried confirmation returned the
/// redemption created by the first attempt.
@freezed
abstract class Confirmation with _$Confirmation {
  const factory Confirmation({required String status, required RedemptionReceipt redemption, @Default(false) bool replayed}) = _Confirmation;
  factory Confirmation.fromJson(Map<String, dynamic> json) => _$ConfirmationFromJson(json);
}
