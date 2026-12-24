import '../../../core/models/page.dart';
import '../../../core/network/api_client.dart';
import 'history_models.dart';

class HistoryQuery {
  const HistoryQuery({this.from, this.to, this.restaurantId});
  final DateTime? from;
  final DateTime? to;
  final String? restaurantId;

  static String? _date(DateTime? d) =>
      d == null ? null : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toQuery(int page, int pageSize) => {
    'from': _date(from),
    'to': _date(to),
    'restaurantId': restaurantId,
    'page': page,
    'pageSize': pageSize,
    'sortOrder': 'desc',
  };

  @override
  bool operator ==(Object other) => other is HistoryQuery && other.from == from && other.to == to && other.restaurantId == restaurantId;

  @override
  int get hashCode => Object.hash(from, to, restaurantId);
}

class HistoryRepository {
  HistoryRepository(this._api);
  final ApiClient _api;

  Future<PageResult<Redemption>> redemptions(HistoryQuery query, {int page = 1, int pageSize = 20}) =>
      _api.get('/users/me/redemptions', query: query.toQuery(page, pageSize), decode: (j) => PageResult.fromJson(asMap(j), Redemption.fromJson));
}
