import 'dart:convert';
import 'dart:io';

import 'package:business_lunch_user/core/config/app_config.dart';
import 'package:business_lunch_user/core/device/device_identity.dart';
import 'package:business_lunch_user/core/network/api_client.dart';
import 'package:business_lunch_user/core/storage/key_value_store.dart';
import 'package:business_lunch_user/core/storage/token_storage.dart';

/// Live scenario support: the app's real ApiClient against a running backend.
/// Enabled with LIVE_API_URL and LIVE_STATE (state shared with the admin and partner stages).
final liveApiUrl = Platform.environment['LIVE_API_URL'];
final liveStatePath = Platform.environment['LIVE_STATE'];
final String? liveSkip = liveApiUrl == null || liveStatePath == null ? 'Set LIVE_API_URL and LIVE_STATE to run the live scenario' : null;

Map<String, dynamic> readState() => jsonDecode(File(liveStatePath!).readAsStringSync()) as Map<String, dynamic>;

void writeState(Map<String, dynamic> state) => File(liveStatePath!).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(state));

/// One installation of the app: its own secure store, device id and session.
class AppSession {
  AppSession({String? deviceId}) {
    if (deviceId != null) store.write('device_id', deviceId);
    tokens = TokenStorage(store);
    identity = DeviceIdentity(store);
    credentials = DeviceCredentials(store);
    api = ApiClient(config: AppConfig(environment: 'development', apiBaseUrl: liveApiUrl!), tokens: tokens, identity: identity, deviceCredentials: credentials);
  }

  final store = InMemoryKeyValueStore();
  late final TokenStorage tokens;
  late final DeviceIdentity identity;
  late final DeviceCredentials credentials;
  late final ApiClient api;
}
