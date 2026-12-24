import 'package:freezed_annotation/freezed_annotation.dart';

import '../../scanner/data/scan_models.dart';

part 'history_models.freezed.dart';
part 'history_models.g.dart';

@freezed
abstract class StaffRef with _$StaffRef {
  const factory StaffRef({required String id, required String fullName}) = _StaffRef;
  factory StaffRef.fromJson(Map<String, dynamic> json) => _$StaffRefFromJson(json);
}

@freezed
abstract class PartnerRedemption with _$PartnerRedemption {
  const factory PartnerRedemption({
    required String id,
    required String transactionReference,
    required String status,
    required DateTime redemptionDate,
    required DateTime redeemedAt,
    required String restaurantPayoutAmountSnapshot,
    required String currency,
    required String menuNameSnapshot,
    String? lunchMenuId,
    String? cancellationReason,
    required Ref branch,
    Customer? user,
    StaffRef? staff,
  }) = _PartnerRedemption;
  factory PartnerRedemption.fromJson(Map<String, dynamic> json) => _$PartnerRedemptionFromJson(json);
}
