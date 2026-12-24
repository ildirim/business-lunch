import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/discovery/data/discovery_repository.dart';
import '../features/history/data/history_repository.dart';
import '../features/qr/data/qr_repository.dart';
import '../features/subscriptions/data/subscription_repository.dart';
import 'config/app_config.dart';
import 'device/device_identity.dart';
import 'device/device_info.dart';
import 'location/location_service.dart';
import 'network/api_client.dart';
import 'payments/payment_gateway.dart';
import 'push/push_messaging.dart';
import 'storage/key_value_store.dart';
import 'storage/token_storage.dart';

/// Current time (overridden in tests).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Root dependencies. Tests replace them with `ProviderScope(overrides: [...])`.
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());
final keyValueStoreProvider = Provider<KeyValueStore>((ref) => SecureKeyValueStore());
final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage(ref.watch(keyValueStoreProvider)));
final deviceCredentialsProvider = Provider<DeviceCredentials>((ref) => DeviceCredentials(ref.watch(keyValueStoreProvider)));
final deviceIdentityProvider = Provider<DeviceIdentity>((ref) => DeviceIdentity(ref.watch(keyValueStoreProvider)));
final deviceDescriberProvider = Provider<DeviceDescriber>((ref) => const PlatformDeviceDescriber());
final locationServiceProvider = Provider<LocationService>((ref) => const GeolocatorLocationService());
final pushMessagingProvider = Provider<PushMessaging>((ref) => const DisabledPushMessaging());
final paymentGatewayProvider = Provider<PaymentGateway>((ref) => const HostedCheckoutGateway());

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    config: ref.watch(appConfigProvider),
    tokens: ref.watch(tokenStorageProvider),
    identity: ref.watch(deviceIdentityProvider),
    deviceCredentials: ref.watch(deviceCredentialsProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider)));
final discoveryRepositoryProvider = Provider<DiscoveryRepository>((ref) => DiscoveryRepository(ref.watch(apiClientProvider)));
final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) => SubscriptionRepository(ref.watch(apiClientProvider)));
final historyRepositoryProvider = Provider<HistoryRepository>((ref) => HistoryRepository(ref.watch(apiClientProvider)));
final qrRepositoryProvider = Provider<QrRepository>((ref) => QrRepository(ref.watch(apiClientProvider)));
