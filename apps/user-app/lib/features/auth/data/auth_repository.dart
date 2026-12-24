import '../../../core/network/api_client.dart';
import 'auth_models.dart';

/// Account endpoints: `/auth/*` and `/users/me*`.
class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  Future<AuthResult> register({required String fullName, required String email, required String phone, required String password, String? invitationCode}) =>
      _api.post(
        '/auth/register',
        anonymous: true,
        body: {
          'fullName': fullName,
          'email': email,
          'phone': phone,
          'password': password,
          if (invitationCode != null) ...{'accountType': 'B2B', 'invitationCode': invitationCode},
        },
        decode: (j) => AuthResult.fromJson(asMap(j)),
      );

  Future<AuthResult> login({required String login, required String password, required String deviceId}) => _api.post(
    '/auth/login',
    anonymous: true,
    body: {'login': login, 'password': password, 'deviceId': deviceId},
    decode: (j) => AuthResult.fromJson(asMap(j)),
  );

  Future<void> logout(String refreshToken) => _api.post('/auth/logout', anonymous: true, body: {'refreshToken': refreshToken}, decode: (_) {});

  Future<void> forgotPassword(String login) => _api.post('/auth/forgot-password', anonymous: true, body: {'login': login}, decode: (_) {});

  Future<void> resetPassword({required String token, required String newPassword}) =>
      _api.post('/auth/reset-password', anonymous: true, body: {'token': token, 'newPassword': newPassword}, decode: (_) {});

  /// `channel`: EMAIL or PHONE.
  Future<DateTime> sendVerification(String channel) =>
      _api.post('/auth/verification/send', body: {'channel': channel}, decode: (j) => DateTime.parse(asMap(j)['expiresAt'] as String));

  Future<void> confirmVerification(String channel, String code) =>
      _api.post('/auth/verification/confirm', body: {'channel': channel, 'code': code}, decode: (_) {});

  Future<UserProfile> me() => _api.get('/users/me', decode: (j) => UserProfile.fromJson(asMap(j)));

  Future<UserProfile> updateMe({String? fullName, String? email, String? phone}) =>
      _api.patch('/users/me', body: {'fullName': ?fullName, 'email': ?email, 'phone': ?phone}, decode: (j) => UserProfile.fromJson(asMap(j)));

  Future<List<RegisteredDevice>> devices() => _api.get('/users/me/devices', decode: (j) => asList(j).map(RegisteredDevice.fromJson).toList());

  Future<DeviceRegistration> registerDevice({
    required String deviceId,
    required String platform,
    String? model,
    String? appVersion,
    String? pushToken,
    required String password,
  }) => _api.post(
    '/users/me/devices',
    body: {'deviceId': deviceId, 'platform': platform, 'model': ?model, 'appVersion': ?appVersion, 'pushToken': ?pushToken, 'password': password},
    decode: (j) => DeviceRegistration.fromJson(asMap(j)),
  );

  Future<void> revokeDevice(String id) => _api.delete('/users/me/devices/$id');

  Future<UserProfile> acceptInvitation(String code) =>
      _api.post('/users/me/company-invitations/accept', body: {'invitationCode': code}, decode: (j) => UserProfile.fromJson(asMap(j)));
}
