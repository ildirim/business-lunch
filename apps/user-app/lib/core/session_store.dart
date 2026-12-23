import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// What must survive a restart of the app.
abstract interface class SessionStore {
  Future<String?> readRefreshToken();
  Future<void> writeRefreshToken(String token);
  Future<void> clearRefreshToken();

  /// Random identifier of this installation. Created once and kept on sign-out.
  Future<String> deviceId();
}

/// Keychain on iOS, Keystore-encrypted storage on Android.
class SecureSessionStore implements SessionStore {
  static const _refreshKey = 'refresh_token';
  static const _deviceKey = 'device_id';

  // Not synchronised to other devices: both values belong to this phone.
  final _storage = const FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  @override
  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  @override
  Future<void> writeRefreshToken(String token) => _storage.write(key: _refreshKey, value: token);

  @override
  Future<void> clearRefreshToken() => _storage.delete(key: _refreshKey);

  @override
  Future<String> deviceId() async {
    final existing = await _storage.read(key: _deviceKey);
    if (existing != null) return existing;
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    await _storage.write(key: _deviceKey, value: id);
    return id;
  }
}
