import '../../../core/network/api_client.dart';
import '../../../core/utils/dates.dart';
import 'statistics_models.dart';

class StatisticsRepository {
  StatisticsRepository(this._api);
  final ApiClient _api;

  /// Redemptions and payouts (OWNER / MANAGER: `reports:read`).
  Future<RedemptionStatistics> redemptions({required String branchId, required DateRange range}) =>
      _api.get('/partner/statistics', query: {'branchId': branchId, ...range.toQuery()}, decode: (j) => RedemptionStatistics.fromJson(asMap(j)));

  /// Scan outcomes and pending confirmations (all staff with `redemptions:read`).
  Future<ScanActivity> activity({required String branchId, required DateRange range}) =>
      _api.get('/partner/qr/activity', query: {'branchId': branchId, ...range.toQuery()}, decode: (j) => ScanActivity.fromJson(asMap(j)));
}
