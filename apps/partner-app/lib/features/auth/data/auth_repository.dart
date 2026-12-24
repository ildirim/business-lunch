import '../../../core/network/api_client.dart';
import 'auth_models.dart';

/// `/partner/auth/*` and `/partner/me`.
class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  /// [deviceId] binds the session to this scanner device; scans are only accepted from it.
  Future<StaffLogin> login({required String login, required String password, required String deviceId}) => _api.post(
    '/partner/auth/login',
    anonymous: true,
    body: {'login': login, 'password': password, 'deviceId': deviceId},
    decode: (j) => StaffLogin.fromJson(asMap(j)),
  );

  Future<void> logout(String refreshToken) => _api.post('/partner/auth/logout', anonymous: true, body: {'refreshToken': refreshToken}, decode: (_) {});

  Future<void> forgotPassword(String login) => _api.post('/partner/auth/forgot-password', anonymous: true, body: {'login': login}, decode: (_) {});

  Future<void> resetPassword({required String token, required String newPassword}) =>
      _api.post('/partner/auth/reset-password', anonymous: true, body: {'token': token, 'newPassword': newPassword}, decode: (_) {});

  Future<StaffProfile> me() => _api.get('/partner/me', decode: (j) => StaffProfile.fromJson(asMap(j)));
}
