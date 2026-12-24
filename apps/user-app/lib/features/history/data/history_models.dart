import 'package:freezed_annotation/freezed_annotation.dart';

part 'history_models.freezed.dart';
part 'history_models.g.dart';

@freezed
abstract class HistoryRestaurant with _$HistoryRestaurant {
  const factory HistoryRestaurant({required String id, required String name, String? logoUrl}) = _HistoryRestaurant;
  factory HistoryRestaurant.fromJson(Map<String, dynamic> json) => _$HistoryRestaurantFromJson(json);
}

@freezed
abstract class HistoryBranch with _$HistoryBranch {
  const factory HistoryBranch({required String id, required String name, String? addressLine, String? city}) = _HistoryBranch;
  factory HistoryBranch.fromJson(Map<String, dynamic> json) => _$HistoryBranchFromJson(json);
}

@freezed
abstract class Redemption with _$Redemption {
  const factory Redemption({
    required String id,
    required String transactionReference,
    required String status,
    required DateTime redemptionDate,
    required DateTime redeemedAt,
    required String menuNameSnapshot,
    required String regularPriceSnapshot,
    required String currency,
    String? lunchMenuId,
    required HistoryRestaurant restaurant,
    required HistoryBranch branch,
  }) = _Redemption;
  factory Redemption.fromJson(Map<String, dynamic> json) => _$RedemptionFromJson(json);
}
