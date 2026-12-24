import 'package:business_lunch_partner/app/app.dart';
import 'package:business_lunch_partner/core/config/app_config.dart';
import 'package:business_lunch_partner/core/device/device_identity.dart';
import 'package:business_lunch_partner/core/feedback/scan_feedback.dart';
import 'package:business_lunch_partner/core/location/location_service.dart';
import 'package:business_lunch_partner/core/network/api_client.dart';
import 'package:business_lunch_partner/core/providers.dart';
import 'package:business_lunch_partner/core/storage/key_value_store.dart';
import 'package:business_lunch_partner/core/storage/token_storage.dart';
import 'package:business_lunch_partner/features/scanner/presentation/scanner_camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_backend.dart';
import 'fixtures.dart';

const testDeviceId = '0f8fad5b-d9cb-469f-a165-70867728950e';
const testConfig = AppConfig(environment: 'test', apiBaseUrl: 'http://api.test/api/v1');

class FakeLocationService implements LocationService {
  Object? error;
  int calls = 0;

  @override
  Future<LocationFix?> approximateFix() async => null;

  @override
  Future<LocationFix> preciseFix() async {
    calls++;
    if (error != null) throw error!;
    return LocationFix(latitude: 40.3777, longitude: 49.892, accuracyMeters: 10, capturedAt: DateTime.utc(2027, 3, 10, 9), isMocked: false);
  }

  @override
  Future<void> openAppSettings() async {}

  @override
  Future<void> openLocationSettings() async {}
}

class FakeFeedback implements ScanFeedback {
  int successes = 0;
  int failures = 0;

  @override
  Future<void> success() async => successes++;

  @override
  Future<void> failure() async => failures++;
}

/// Stands in for the camera: tests "scan" a value with [emit].
class FakeCamera implements ScannerCamera {
  void Function(String value)? _onDetected;
  bool paused = false;

  void emit(String value) => _onDetected?.call(value);

  @override
  Widget build(BuildContext context, {required void Function(String value) onDetected, required bool paused}) {
    _onDetected = onDetected;
    this.paused = paused;
    return const ColoredBox(key: Key('fake.camera'), color: Colors.black);
  }
}

class TestEnv {
  TestEnv() {
    api = ApiClient(config: testConfig, tokens: TokenStorage(store), identity: DeviceIdentity(store));
    api.dio.httpClientAdapter = backend.adapter;
    api.refreshAdapter = backend.adapter;
  }

  final backend = FakeBackend();
  final store = InMemoryKeyValueStore();
  final location = FakeLocationService();
  final feedback = FakeFeedback();
  final camera = FakeCamera();
  late final ApiClient api;
  DateTime Function() clock = DateTime.now;

  List<Override> get overrides => [
    appConfigProvider.overrideWithValue(testConfig),
    keyValueStoreProvider.overrideWithValue(store),
    apiClientProvider.overrideWithValue(api),
    locationServiceProvider.overrideWithValue(location),
    scanFeedbackProvider.overrideWithValue(feedback),
    scannerCameraProvider.overrideWithValue(camera),
    clockProvider.overrideWith(
      (ref) =>
          () => clock(),
    ),
  ];

  ProviderContainer container() => ProviderContainer(overrides: overrides, retry: (_, _) => null);

  /// A signed-in staff member; with [branches] > 1 and no saved choice they must pick a branch.
  Future<void> seed({bool signedIn = false, String role = 'MANAGER', List<Map<String, dynamic>>? branches, String? savedBranch}) async {
    await store.write('device_id', testDeviceId);
    final list = branches ?? [Fx.branch()];
    backend.reply('GET', '/partner/branches', list);
    for (final b in list) {
      backend.reply('GET', '/partner/branches/${b['id']}', b);
    }
    backend.reply(
      'GET',
      '/partner/me',
      Fx.staff(
        role: role,
        branches: [for (final b in list) Fx.assigned(id: b['id'] as String, name: b['name'] as String)],
      ),
    );
    if (signedIn) await store.write('staff_session_tokens', '{"accessToken":"access-1","refreshToken":"refresh-1"}');
    if (savedBranch != null) await store.write('active_branch_s1', savedBranch);
  }

  /// Stubs for the dashboard of the active branch.
  void stubDashboard() {
    backend.reply('GET', '/partner/qr/activity', Fx.activity());
    backend.reply('GET', '/partner/statistics', Fx.statistics());
    backend.reply('GET', '/partner/redemptions', Fx.page([Fx.redemption()], total: 12));
    backend.reply('GET', '/partner/branches/b1/menus', [Fx.menu()]);
    backend.reply('GET', '/notifications/me', Fx.page(const []));
  }

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(overrides: overrides, retry: (_, _) => null, child: const PartnerApp()));
    await settle(tester);
  }
}

Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}
