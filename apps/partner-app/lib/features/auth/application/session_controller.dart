import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/storage/token_storage.dart';
import '../../branches/data/branch_models.dart';
import '../data/auth_models.dart';

enum SessionStatus {
  /// Restoring the session at start-up.
  unknown,

  /// Not signed in.
  signedOut,

  /// Signed in; an active branch must be chosen.
  needsBranch,

  /// Signed in with an active branch.
  ready,
}

class SessionState {
  const SessionState({required this.status, this.staff, this.branches = const [], this.branchId, this.notice});

  final SessionStatus status;
  final StaffProfile? staff;

  /// Branches the API reports as assigned to this staff member (the only ones they may use).
  final List<Branch> branches;
  final String? branchId;

  /// Why the user was signed out (e.g. `SESSION_EXPIRED`).
  final String? notice;

  static const unknown = SessionState(status: SessionStatus.unknown);

  Branch? get branch => branches.where((b) => b.id == branchId).firstOrNull;

  bool can(String permission) => staff?.can(permission) ?? false;

  SessionState copyWith({
    SessionStatus? status,
    StaffProfile? staff,
    List<Branch>? branches,
    String? branchId,
    bool clearBranch = false,
    String? notice,
    bool clearNotice = false,
  }) => SessionState(
    status: status ?? this.status,
    staff: staff ?? this.staff,
    branches: branches ?? this.branches,
    branchId: clearBranch ? null : branchId ?? this.branchId,
    notice: clearNotice ? null : notice ?? this.notice,
  );
}

/// Sign-in, staff profile and the active branch.
///
/// The branch list always comes from `GET /partner/branches` (only assigned branches), and a
/// branch is only activated after `GET /partner/branches/:id` confirms access. The API checks
/// the branch again on every scan, so a stale or tampered selection cannot be used.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    ref.read(apiClientProvider).onSessionEnded = _onSessionEnded;
    unawaited(Future<void>.microtask(restore));
    return SessionState.unknown;
  }

  TokenStorage get _tokens => ref.read(tokenStorageProvider);

  String _branchKey(String staffId) => 'active_branch_$staffId';

  Future<void> restore() async {
    if (await _tokens.read() == null) {
      state = const SessionState(status: SessionStatus.signedOut);
      return;
    }
    try {
      await _load(await ref.read(authRepositoryProvider).me());
    } on ApiException catch (error) {
      if (error.isNetworkError) {
        // Offline at start-up: keep the session; screens show their own network errors.
        state = state.copyWith(status: SessionStatus.needsBranch);
        return;
      }
      await _tokens.clear();
      state = SessionState(status: SessionStatus.signedOut, notice: error.code);
    }
  }

  Future<void> login({required String login, required String password}) async {
    final deviceId = await ref.read(deviceIdentityProvider).getOrCreate();
    final result = await ref.read(authRepositoryProvider).login(login: login, password: password, deviceId: deviceId);
    await _tokens.write(SessionTokens(accessToken: result.tokens.accessToken, refreshToken: result.tokens.refreshToken));
    await _load(result.staff);
  }

  Future<void> _load(StaffProfile staff) async {
    final branches = await ref.read(branchRepositoryProvider).list();
    final saved = await ref.read(keyValueStoreProvider).read(_branchKey(staff.id));
    String? branchId;
    if (branches.any((b) => b.id == saved)) {
      branchId = saved;
    } else if (branches.length == 1) {
      branchId = branches.single.id;
    }
    state = SessionState(status: branchId == null ? SessionStatus.needsBranch : SessionStatus.ready, staff: staff, branches: branches, branchId: branchId);
  }

  /// Activates a branch after the API confirms this staff member may operate it.
  Future<void> selectBranch(String branchId) async {
    final staff = state.staff;
    if (staff == null) return;
    final branch = await ref.read(branchRepositoryProvider).get(branchId);
    final branches = [for (final b in state.branches) b.id == branch.id ? branch : b];
    if (!branches.any((b) => b.id == branch.id)) branches.add(branch);
    await ref.read(keyValueStoreProvider).write(_branchKey(staff.id), branch.id);
    state = state.copyWith(status: SessionStatus.ready, branches: branches, branchId: branch.id);
  }

  /// Re-reads the assignment (e.g. after the API reported the branch as not authorized).
  Future<void> reloadBranches() async {
    final staff = state.staff ?? await ref.read(authRepositoryProvider).me();
    final branches = await ref.read(branchRepositoryProvider).list();
    final keep = branches.any((b) => b.id == state.branchId);
    state = SessionState(
      status: keep ? SessionStatus.ready : SessionStatus.needsBranch,
      staff: staff,
      branches: branches,
      branchId: keep ? state.branchId : null,
    );
  }

  void updateBranch(Branch branch) => state = state.copyWith(branches: [for (final b in state.branches) b.id == branch.id ? branch : b]);

  Future<void> logout() async {
    final tokens = await _tokens.read();
    try {
      if (tokens != null) await ref.read(authRepositoryProvider).logout(tokens.refreshToken);
    } on ApiException {
      // Signing out locally still succeeds when the API is unreachable.
    } finally {
      await _tokens.clear();
      state = const SessionState(status: SessionStatus.signedOut);
    }
  }

  void clearNotice() => state = state.copyWith(clearNotice: true);

  void _onSessionEnded(String code) {
    if (state.status == SessionStatus.signedOut) return;
    state = SessionState(status: SessionStatus.signedOut, notice: code);
  }
}

final sessionControllerProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);

/// The active branch id (null until one is chosen).
final activeBranchIdProvider = Provider<String?>((ref) => ref.watch(sessionControllerProvider.select((s) => s.branchId)));
