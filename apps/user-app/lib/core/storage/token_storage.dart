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

/// The signed-in session, kept in the platform keystore (Keychain / Android Keystore).
class TokenStorage {
  TokenStorage(this._store);

  static const _key = 'session_tokens';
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

/// Server-issued device secret for this installation (proof of the bound device).
class DeviceCredentials {
  DeviceCredentials(this._store);

  static const _secretKey = 'device_secret';
  static const _accountKey = 'device_account';
  final KeyValueStore _store;

  Future<String?> secretFor(String userId) async {
    final account = await _store.read(_accountKey);
    if (account != userId) return null;
    return _store.read(_secretKey);
  }

  Future<String?> currentSecret() => _store.read(_secretKey);

  Future<void> save(String userId, String secret) async {
    await _store.write(_accountKey, userId);
    await _store.write(_secretKey, secret);
  }

  Future<void> clear() async {
    await _store.delete(_accountKey);
    await _store.delete(_secretKey);
  }
}
