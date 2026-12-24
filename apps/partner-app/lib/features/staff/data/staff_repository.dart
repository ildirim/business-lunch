import '../../../core/models/page.dart';
import '../../../core/network/api_client.dart';
import 'staff_models.dart';

/// Read-only staff directory (`staff:read`: OWNER / MANAGER).
class StaffRepository {
  StaffRepository(this._api);
  final ApiClient _api;

  Future<PageResult<StaffMember>> list({String? branchId, String? search, int page = 1}) => _api.get(
    '/partner/staff',
    query: {'branchId': branchId, 'search': search, 'page': page, 'pageSize': 50, 'sortBy': 'fullName', 'sortOrder': 'asc'},
    decode: (j) => PageResult.fromJson(asMap(j), StaffMember.fromJson),
  );

  Future<StaffMember> get(String id) => _api.get('/partner/staff/$id', decode: (j) => StaffMember.fromJson(asMap(j)));
}
