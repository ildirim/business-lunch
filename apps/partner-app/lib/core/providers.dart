import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/branches/data/branch_repository.dart';
import '../features/history/data/history_repository.dart';
import '../features/notifications/data/notification_repository.dart';
import '../features/scanner/data/scan_repository.dart';
import '../features/staff/data/staff_repository.dart';
import '../features/statistics/data/statistics_repository.dart';
import 'config/app_config.dart';
import 'device/device_identity.dart';
import 'feedback/scan_feedback.dart';
import 'location/location_service.dart';
import 'network/api_client.dart';
import 'push/push_messaging.dart';
import 'storage/key_value_store.dart';
import 'storage/token_storage.dart';

/// Current time (overridden in tests).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Root dependencies. Tests replace them with `ProviderScope(overrides: [...])`.
final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());
final keyValueStoreProvider = Provider<KeyValueStore>((ref) => SecureKeyValueStore());
final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage(ref.watch(keyValueStoreProvider)));
final deviceIdentityProvider = Provider<DeviceIdentity>((ref) => DeviceIdentity(ref.watch(keyValueStoreProvider)));
final locationServiceProvider = Provider<LocationService>((ref) => const GeolocatorLocationService(maxAccuracyMeters: 150));
final pushMessagingProvider = Provider<PushMessaging>((ref) => const DisabledPushMessaging());
final scanFeedbackProvider = Provider<ScanFeedback>((ref) => const DeviceScanFeedback());

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(config: ref.watch(appConfigProvider), tokens: ref.watch(tokenStorageProvider), identity: ref.watch(deviceIdentityProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider)));
final branchRepositoryProvider = Provider<BranchRepository>((ref) => BranchRepository(ref.watch(apiClientProvider)));
final scanRepositoryProvider = Provider<ScanRepository>((ref) => ScanRepository(ref.watch(apiClientProvider)));
final historyRepositoryProvider = Provider<HistoryRepository>((ref) => HistoryRepository(ref.watch(apiClientProvider)));
final statisticsRepositoryProvider = Provider<StatisticsRepository>((ref) => StatisticsRepository(ref.watch(apiClientProvider)));
final staffRepositoryProvider = Provider<StaffRepository>((ref) => StaffRepository(ref.watch(apiClientProvider)));
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) => NotificationRepository(ref.watch(apiClientProvider)));
