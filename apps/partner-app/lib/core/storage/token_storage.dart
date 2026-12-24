import 'dart:convert';

import 'key_value_store.dart';

class SessionTokens {
  const SessionTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  Map<String, String> toJson() => {'accessToken': accessToken, 'refreshToken': refreshToken};

  static SessionTokens? tryParse(String raw) {
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return SessionTokens(accessToken: json['accessToken'] as String, refreshToken: json['refreshToken'] as String);
    } catch (_) {
      return null;
    }
  }
}

/// The signed-in staff session, kept in the platform keystore (Keychain / Android Keystore).
class TokenStorage {
  TokenStorage(this._store);

  static const _key = 'staff_session_tokens';
  final KeyValueStore _store;
  SessionTokens? _cache;

  Future<SessionTokens?> read() async {
    if (_cache != null) return _cache;
    final raw = await _store.read(_key);
    if (raw == null) return null;
    _cache = SessionTokens.tryParse(raw);
    if (_cache == null) await _store.delete(_key);
    return _cache;
  }

  Future<void> write(SessionTokens tokens) async {
    _cache = tokens;
    await _store.write(_key, jsonEncode(tokens.toJson()));
  }

  Future<void> clear() async {
    _cache = null;
    await _store.delete(_key);
  }
}
