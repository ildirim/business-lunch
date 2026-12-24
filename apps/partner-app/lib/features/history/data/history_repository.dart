import '../../../core/models/page.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/dates.dart';
import 'history_models.dart';

class HistoryQuery {
  const HistoryQuery({required this.branchId, this.range, this.menuId, this.status});
  final String branchId;
  final DateRange? range;
  final String? menuId;

  /// COMPLETED or CANCELLED.
  final String? status;

  HistoryQuery copyWith({DateRange? range, bool clearRange = false, String? menuId, bool clearMenu = false, String? status, bool clearStatus = false}) =>
      HistoryQuery(
        branchId: branchId,
        range: clearRange ? null : range ?? this.range,
        menuId: clearMenu ? null : menuId ?? this.menuId,
        status: clearStatus ? null : status ?? this.status,
      );

  Map<String, dynamic> toQuery(int page, int pageSize) => {
    'branchId': branchId,
    ...?range?.toQuery(),
    'lunchMenuId': menuId,
    'status': status,
    'page': page,
    'pageSize': pageSize,
    'sortOrder': 'desc',
  };

  @override
  bool operator ==(Object other) =>
      other is HistoryQuery && other.branchId == branchId && other.range == range && other.menuId == menuId && other.status == status;

  @override
  int get hashCode => Object.hash(branchId, range, menuId, status);
}

class HistoryRepository {
  HistoryRepository(this._api);
  final ApiClient _api;

  Future<PageResult<PartnerRedemption>> list(HistoryQuery query, {int page = 1, int pageSize = 20}) =>
      _api.get('/partner/redemptions', query: query.toQuery(page, pageSize), decode: (j) => PageResult.fromJson(asMap(j), PartnerRedemption.fromJson));
}
