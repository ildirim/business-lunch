import 'package:business_lunch_partner/core/device/device_identity.dart';
import 'package:business_lunch_partner/core/storage/key_value_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final uuidV4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

  test('creates a UUID v4 once and reuses it', () async {
    final store = InMemoryKeyValueStore();
    final first = await DeviceIdentity(store).getOrCreate();
    final second = await DeviceIdentity(store).getOrCreate();
    expect(first, matches(uuidV4));
    expect(second, first);
  });

  test('replaces a corrupted stored id', () async {
    final store = InMemoryKeyValueStore();
    await store.write('device_id', 'garbage');
    final id = await DeviceIdentity(store).getOrCreate();
    expect(id, matches(uuidV4));
    expect(await store.read('device_id'), id);
  });
}
