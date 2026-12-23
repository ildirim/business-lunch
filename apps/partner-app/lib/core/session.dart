import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'api_exception.dart';
import 'profile.dart';

/// Overridden in bootstrap.dart, and in tests.
final apiClientProvider = Provider<ApiClient>(
  (ref) => throw UnimplementedError('apiClientProvider must be overridden'),
);

sealed class SessionState {
  const SessionState();
}

class SessionLoading extends SessionState {
  const SessionLoading();
}

/// Tokens exist but the server could not be reached to use them.
class SessionOffline extends SessionState {
  const SessionOffline();
}

class SignedOut extends SessionState {
  const SignedOut();
}

class SignedIn extends SessionState {
  const SignedIn(this.profile);
  final Profile profile;
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

/// Id of the signed-in account. Data providers watch it, so that nothing outlives a sign-out.
final accountIdProvider = Provider<String?>(
  (ref) => switch (ref.watch(sessionProvider)) {
    SignedIn(:final profile) => profile.id,
    _ => null,
  },
);

class SessionNotifier extends Notifier<SessionState> {
  ApiClient get _api => ref.read(apiClientProvider);

  @override
  SessionState build() {
    _api.onSessionLost = () => state = const SignedOut();
    Future.microtask(restore);
    return const SessionLoading();
  }

  Future<void> restore() async {
    state = const SessionLoading();
    try {
      if (await _api.restoreSession()) {
        await _loadProfile();
      } else {
        state = const SignedOut();
      }
    } on ApiException catch (error) {
      state = error.status == 401 ? const SignedOut() : const SessionOffline();
    }
  }

  /// [action] is `login` or `register`. Throws [ApiException] when it is refused.
  Future<void> open(String action, Json body) async {
    await _api.openSession(action, body);
    await _loadProfile();
  }

  Future<void> signOut() async {
    await _api.closeSession();
    state = const SignedOut();
  }

  Future<void> _loadProfile() async =>
      state = SignedIn(Profile.fromJson(await _api.get<Json>('/auth/me')));
}
