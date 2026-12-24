import '../../../core/network/api_client.dart';
import 'branch_models.dart';

/// `/partner/branches*`: only the branches assigned to the signed-in staff member.
class BranchRepository {
  BranchRepository(this._api);
  final ApiClient _api;

  Future<List<Branch>> list() => _api.get('/partner/branches', decode: (j) => asList(j).map(Branch.fromJson).toList());

  Future<Branch> get(String id) => _api.get('/partner/branches/$id', decode: (j) => Branch.fromJson(asMap(j)));

  Future<List<BranchMenu>> menus(String branchId) => _api.get('/partner/branches/$branchId/menus', decode: (j) => asList(j).map(BranchMenu.fromJson).toList());

  /// OWNER / MANAGER only (`branches:operate`).
  Future<Branch> setLunchAvailability(String branchId, bool available) =>
      _api.patch('/partner/branches/$branchId/lunch-availability', body: {'isLunchAvailable': available}, decode: (j) => Branch.fromJson(asMap(j)));
}
