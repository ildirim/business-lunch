import 'package:freezed_annotation/freezed_annotation.dart';

part 'statistics_models.freezed.dart';
part 'statistics_models.g.dart';

@freezed
abstract class Payable with _$Payable {
  const factory Payable({required String currency, required int count, required String payoutAmount}) = _Payable;
  factory Payable.fromJson(Map<String, dynamic> json) => _$PayableFromJson(json);
}

@freezed
abstract class Totals with _$Totals {
  const factory Totals({required int completed, required int cancelled, @Default(<Payable>[]) List<Payable> payableByCurrency}) = _Totals;
  factory Totals.fromJson(Map<String, dynamic> json) => _$TotalsFromJson(json);
}

@freezed
abstract class DayCount with _$DayCount {
  const factory DayCount({required String date, required int count}) = _DayCount;
  factory DayCount.fromJson(Map<String, dynamic> json) => _$DayCountFromJson(json);
}

@freezed
abstract class MenuCount with _$MenuCount {
  const factory MenuCount({required String lunchMenuId, required String name, required int count}) = _MenuCount;
  factory MenuCount.fromJson(Map<String, dynamic> json) => _$MenuCountFromJson(json);
}

/// `GET /partner/statistics` (redemptions and payouts; OWNER / MANAGER).
@freezed
abstract class RedemptionStatistics with _$RedemptionStatistics {
  const factory RedemptionStatistics({required Totals totals, @Default(<DayCount>[]) List<DayCount> byDay, @Default(<MenuCount>[]) List<MenuCount> topMenus}) =
      _RedemptionStatistics;
  factory RedemptionStatistics.fromJson(Map<String, dynamic> json) => _$RedemptionStatisticsFromJson(json);
}

@freezed
abstract class ScanCounts with _$ScanCounts {
  const factory ScanCounts({required int verified, required int rejected, required int confirmed, required int confirmRejected}) = _ScanCounts;
  factory ScanCounts.fromJson(Map<String, dynamic> json) => _$ScanCountsFromJson(json);
}

@freezed
abstract class CodeCount with _$CodeCount {
  const factory CodeCount({required String code, required int count}) = _CodeCount;
  factory CodeCount.fromJson(Map<String, dynamic> json) => _$CodeCountFromJson(json);
}

/// `GET /partner/qr/activity`: scan outcomes and codes awaiting confirmation now.
@freezed
abstract class ScanActivity with _$ScanActivity {
  const ScanActivity._();
  const factory ScanActivity({required ScanCounts scans, @Default(<CodeCount>[]) List<CodeCount> failedByCode, required int pendingConfirmations}) =
      _ScanActivity;
  factory ScanActivity.fromJson(Map<String, dynamic> json) => _$ScanActivityFromJson(json);

  int get failed => scans.rejected + scans.confirmRejected;
}
