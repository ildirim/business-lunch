import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/providers.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_models.dart';

enum SessionStatus {
  /// Restoring the session at start-up.
  unknown,

  /// Not signed in.
  signedOut,

  /// Signed in, but this installation is not the account's bound device yet.
  deviceRequired,

  /// Signed in on the bound device.
  ready,
}

class SessionState {
  const SessionState({required this.status, this.user, this.notice});

  final SessionStatus status;
  final UserProfile? user;

  /// Why the user was signed out (e.g. `SESSION_REVOKED` when another device was registered).
  final String? notice;

  static const unknown = SessionState(status: SessionStatus.unknown);

  SessionState copyWith({SessionStatus? status, UserProfile? user, String? notice, bool clearNotice = false}) =>
      SessionState(status: status ?? this.status, user: user ?? this.user, notice: clearNotice ? null : notice ?? this.notice);
}

/// Owns sign-in state and the one-active-device rule:
///  * after sign-in the app checks whether this installation is the account's bound device
///    (the server confirms the binding and the device secret is in secure storage);
///  * otherwise the user re-enters the password to bind it, which signs every other device out;
///  * when the server revokes the session (another device was bound, account suspended), the
///    user is signed out with an explanation.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    ref.read(apiClientProvider).onSessionEnded = _onSessionEnded;
    unawaited(Future<void>.microtask(restore));
    return SessionState.unknown;
  }

  TokenStorage get _tokens => ref.read(tokenStorageProvider);

  Future<void> restore() async {
    final tokens = await _tokens.read();
    if (tokens == null) {
      state = const SessionState(status: SessionStatus.signedOut);
      return;
    }
    try {
      await _loadSignedIn();
    } on ApiException catch (error) {
      // Offline at start-up: keep the session; screens show their own network errors.
      if (error.isNetworkError) {
        state = state.copyWith(status: SessionStatus.ready);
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
    await _loadSignedIn(user: result.user);
  }

  Future<void> register({required String fullName, required String email, required String phone, required String password, String? invitationCode}) async {
    final result = await ref
        .read(authRepositoryProvider)
        .register(fullName: fullName, email: email, phone: phone, password: password, invitationCode: invitationCode);
    await _tokens.write(SessionTokens(accessToken: result.tokens.accessToken, refreshToken: result.tokens.refreshToken));
    state = SessionState(status: SessionStatus.deviceRequired, user: result.user);
  }

  /// Binds this installation to the account (password re-authentication). Every other device
  /// and session of the account is signed out by the server.
  Future<void> bindThisDevice(String password) async {
    final deviceId = await ref.read(deviceIdentityProvider).getOrCreate();
    final description = await ref.read(deviceDescriberProvider).describe();
    final pushToken = await ref.read(pushMessagingProvider).token();
    final registration = await ref
        .read(authRepositoryProvider)
        .registerDevice(deviceId: deviceId, platform: description.platform, model: description.model, pushToken: pushToken, password: password);
    final user = state.user ?? await ref.read(authRepositoryProvider).me();
    await ref.read(deviceCredentialsProvider).save(user.id, registration.deviceSecret);
    state = SessionState(status: SessionStatus.ready, user: user);
  }

  Future<void> refreshProfile() async {
    final user = await ref.read(authRepositoryProvider).me();
    state = state.copyWith(user: user);
  }

  void updateUser(UserProfile user) => state = state.copyWith(user: user);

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

  Future<void> _loadSignedIn({UserProfile? user}) async {
    final repo = ref.read(authRepositoryProvider);
    final profile = user ?? await repo.me();
    final devices = await repo.devices();
    final deviceId = await ref.read(deviceIdentityProvider).getOrCreate();
    final secret = await ref.read(deviceCredentialsProvider).secretFor(profile.id);
    final bound = devices.any((d) => d.revokedAt == null && d.deviceId == deviceId) && secret != null;
    state = SessionState(status: bound ? SessionStatus.ready : SessionStatus.deviceRequired, user: profile);
  }

  void _onSessionEnded(String code) {
    if (state.status == SessionStatus.signedOut) return;
    state = SessionState(status: SessionStatus.signedOut, notice: code);
  }
}

final sessionControllerProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);
