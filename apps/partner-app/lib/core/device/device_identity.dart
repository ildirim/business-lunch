import 'dart:math';

import '../storage/key_value_store.dart';

/// Stable, installation-scoped device identifier used for account/device binding.
///
/// Generated once (random UUID v4) and kept in secure storage; it is sent as `X-Device-Id`
/// so the backend can bind sessions and QR tokens to a registered device. Reinstalling the
/// app produces a new id, which the backend treats as a new device.
class DeviceIdentity {
  DeviceIdentity(this._store, {Random? random}) : _random = random ?? Random.secure();

  static const _key = 'device_id';
  final KeyValueStore _store;
  final Random _random;
  String? _cached;

  Future<String> getOrCreate() async {
    if (_cached != null) return _cached!;
    final existing = await _store.read(_key);
    if (existing != null && _uuidPattern.hasMatch(existing)) {
      return _cached = existing;
    }
    final created = _uuidV4();
    await _store.write(_key, created);
    return _cached = created;
  }

  static final _uuidPattern = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

  String _uuidV4() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
