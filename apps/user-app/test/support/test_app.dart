import 'package:business_lunch_user/app/app.dart';
import 'package:business_lunch_user/core/config/app_config.dart';
import 'package:business_lunch_user/core/device/device_info.dart';
import 'package:business_lunch_user/core/location/location_service.dart';
import 'package:business_lunch_user/core/maps/geo_point.dart';
import 'package:business_lunch_user/core/maps/map_provider.dart';
import 'package:business_lunch_user/core/network/api_client.dart';
import 'package:business_lunch_user/core/payments/payment_gateway.dart';
import 'package:business_lunch_user/core/providers.dart';
import 'package:business_lunch_user/core/storage/key_value_store.dart';
import 'package:business_lunch_user/core/storage/token_storage.dart';
import 'package:business_lunch_user/core/device/device_identity.dart';
import 'package:business_lunch_user/features/subscriptions/data/subscription_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_backend.dart';
import 'fixtures.dart';

const testDeviceId = '0f8fad5b-d9cb-469f-a165-70867728950e';
const testConfig = AppConfig(environment: 'test', apiBaseUrl: 'http://api.test/api/v1', paymentGateway: 'sandbox');

class FakeLocationService implements LocationService {
  LocationFix? approximate = LocationFix(latitude: 40.3777, longitude: 49.892, accuracyMeters: 20, capturedAt: DateTime.utc(2027, 3, 10, 9), isMocked: false);
  Object? preciseError;
  Duration preciseDelay = Duration.zero;
  int preciseCalls = 0;
  int settingsOpened = 0;

  LocationFix get precise => LocationFix(latitude: 40.3778, longitude: 49.8921, accuracyMeters: 12, capturedAt: DateTime.utc(2027, 3, 10, 9), isMocked: false);

  @override
  Future<LocationFix?> approximateFix() async => approximate;

  @override
  Future<LocationFix> preciseFix() async {
    preciseCalls++;
    if (preciseDelay > Duration.zero) await Future<void>.delayed(preciseDelay);
    if (preciseError != null) throw preciseError!;
    return precise;
  }

  @override
  Future<void> openAppSettings() async => settingsOpened++;

  @override
  Future<void> openLocationSettings() async => settingsOpened++;
}

class FakeMapProvider implements MapProvider {
  GeoBounds? bounds = (const GeoPoint(40.3, 49.8), const GeoPoint(40.5, 50.0));

  @override
  Widget buildMap({
    required GeoPoint initialCenter,
    double initialZoom = 14,
    List<MapMarker> markers = const [],
    void Function(MapMarker marker)? onMarkerTap,
    void Function(GeoBounds bounds)? onCameraIdle,
    bool showMyLocation = false,
  }) {
    if (onCameraIdle != null && bounds != null) WidgetsBinding.instance.addPostFrameCallback((_) => onCameraIdle(bounds!));
    return Column(
      children: [
        for (final m in markers)
          TextButton(key: Key('marker.${m.id}'), onPressed: onMarkerTap == null ? null : () => onMarkerTap(m), child: Text('marker:${m.title}')),
      ],
    );
  }
}

class FakePaymentGateway implements PaymentGateway {
  final started = <Payment>[];

  @override
  Future<PaymentLaunch> start(Payment payment) async {
    started.add(payment);
    return payment.checkoutUrl == null ? PaymentLaunch.awaitingProvider : PaymentLaunch.openedCheckout;
  }
}

class FakeDescriber implements DeviceDescriber {
  @override
  Future<DeviceDescription> describe() async => const DeviceDescription(platform: 'ANDROID', model: 'Pixel 9');
}

/// Everything a test needs: fake API, storage, location, maps, payments.
class TestEnv {
  TestEnv() {
    api = ApiClient(config: testConfig, tokens: TokenStorage(store), identity: DeviceIdentity(store), deviceCredentials: DeviceCredentials(store));
    api.dio.httpClientAdapter = backend.adapter;
    api.refreshAdapter = backend.adapter;
  }

  final backend = FakeBackend();
  final store = InMemoryKeyValueStore();
  final location = FakeLocationService();
  final map = FakeMapProvider();
  final payments = FakePaymentGateway();
  late final ApiClient api;
  DateTime Function() clock = DateTime.now;

  List<Override> get overrides => [
    appConfigProvider.overrideWithValue(testConfig),
    keyValueStoreProvider.overrideWithValue(store),
    apiClientProvider.overrideWithValue(api),
    locationServiceProvider.overrideWithValue(location),
    mapProviderProvider.overrideWithValue(map),
    paymentGatewayProvider.overrideWithValue(payments),
    deviceDescriberProvider.overrideWithValue(FakeDescriber()),
    clockProvider.overrideWith(
      (ref) =>
          () => clock(),
    ),
  ];

  ProviderContainer container() => ProviderContainer(overrides: overrides, retry: (_, _) => null);

  Future<void> seed({bool onboardingDone = true, bool signedIn = false, bool deviceBound = false}) async {
    await store.write('device_id', testDeviceId);
    if (onboardingDone) await store.write('onboarding_done', '1');
    if (signedIn) {
      await store.write('session_tokens', '{"accessToken":"access-1","refreshToken":"refresh-1"}');
      backend.reply('GET', '/users/me', Fx.user());
    }
    if (deviceBound) {
      await store.write('device_account', 'u1');
      await store.write('device_secret', 'secret-1');
      backend.reply('GET', '/users/me/devices', [Fx.device(deviceId: testDeviceId)]);
    } else {
      backend.reply('GET', '/users/me/devices', const []);
    }
  }

  /// Minimal stubs so the home tab renders for a signed-in user.
  void stubHome({bool active = true}) {
    backend.reply('GET', '/subscriptions/me', {'active': active ? Fx.subscription() : null, 'pending': null});
    backend.reply('GET', '/restaurants', Fx.page([Fx.restaurant()], extra: {'context': Fx.context(active: active)}));
    backend.reply('GET', '/users/me/redemptions', Fx.page([Fx.redemption()]));
    backend.reply('GET', '/subscriptions/history', Fx.page(const []));
  }

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(overrides: overrides, retry: (_, _) => null, child: const BusinessLunchApp()));
    await settle(tester);
  }
}

/// Pumps frames for a while without requiring all animations to stop (spinners never do).
Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Unmounts the app so auto-disposed controllers cancel their timers before the test ends.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}
