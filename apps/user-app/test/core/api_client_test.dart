import 'package:business_lunch_user/core/network/api_client.dart';
import 'package:business_lunch_user/core/network/api_exception.dart';
import 'package:business_lunch_user/core/storage/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_adapter.dart';
import '../support/fake_backend.dart';
import '../support/test_app.dart';

void main() {
  late TestEnv env;

  setUp(() async {
    env = TestEnv();
    await env.seed(signedIn: true, deviceBound: true);
  });

  test('unwraps the success envelope and sends auth + device headers', () async {
    final name = await env.api.get('/users/me', decode: (j) => asMap(j)['fullName']);
    expect(name, 'Aysel Məmmədova');
    final request = env.backend.calls('GET', '/users/me').single;
    expect(request.headers['Authorization'], 'Bearer access-1');
    expect(request.headers['X-Device-Id'], testDeviceId);
    expect(request.headers.containsKey('X-Device-Secret'), isFalse);
  });

  test('attaches the device secret only when device proof is requested', () async {
    env.backend.reply('POST', '/qr/generate', {'ok': true});
    await env.api.post('/qr/generate', deviceProof: true, decode: (_) {});
    expect(env.backend.calls('POST', '/qr/generate').single.headers['X-Device-Secret'], 'secret-1');
  });

  test('anonymous requests carry no bearer token', () async {
    env.backend.reply('POST', '/auth/login', {'ok': true});
    await env.api.post('/auth/login', anonymous: true, decode: (_) {});
    expect(env.backend.calls('POST', '/auth/login').single.headers.containsKey('Authorization'), isFalse);
  });

  test('maps API errors to ApiException with the stable code and details', () async {
    env.backend.error('POST', '/qr/generate', 422, 'LOCATION_OUT_OF_RANGE', details: {'distanceMeters': 251.4});
    await expectLater(
      env.api.post('/qr/generate', decode: (_) {}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'LOCATION_OUT_OF_RANGE')
            .having((e) => e.statusCode, 'status', 422)
            .having((e) => (e.details as Map)['distanceMeters'], 'distance', 251.4),
      ),
    );
  });

  test('no connection becomes NO_INTERNET', () async {
    env.api.dio.httpClientAdapter = ThrowingAdapter();
    await expectLater(
      env.api.get('/users/me', decode: (_) {}),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NO_INTERNET').having((e) => e.isNetworkError, 'network', true)),
    );
  });

  test('concurrent 401s share one refresh, then retry with the new token', () async {
    var refreshes = 0;
    env.backend.on('POST', '/auth/refresh', (r) {
      refreshes++;
      expect((r.data as Map)['refreshToken'], 'refresh-1');
      return ok({'accessToken': 'access-2', 'refreshToken': 'refresh-2'});
    });
    env.backend.on(
      'GET',
      '/subscriptions/me',
      (r) => r.headers['Authorization'] == 'Bearer access-2' ? ok({'active': null, 'pending': null}) : apiError(401, 'INVALID_ACCESS_TOKEN'),
    );
    final results = await Future.wait([for (var i = 0; i < 3; i++) env.api.get('/subscriptions/me', decode: asMap)]);
    expect(results, hasLength(3));
    expect(refreshes, 1);
    final stored = await TokenStorage(env.store).read();
    expect(stored!.refreshToken, 'refresh-2');
  });

  test('a rejected refresh ends the session and clears the tokens', () async {
    String? ended;
    env.api.onSessionEnded = (code) => ended = code;
    env.backend.error('GET', '/subscriptions/me', 401, 'INVALID_ACCESS_TOKEN');
    env.backend.error('POST', '/auth/refresh', 401, 'INVALID_REFRESH_TOKEN');
    await expectLater(env.api.get('/subscriptions/me', decode: asMap), throwsA(isA<ApiException>()));
    expect(ended, 'SESSION_EXPIRED');
    expect(await env.store.read('session_tokens'), isNull);
  });

  test('a revoked session (another device bound) is not refreshed', () async {
    String? ended;
    env.api.onSessionEnded = (code) => ended = code;
    env.backend.error('GET', '/subscriptions/me', 401, 'SESSION_REVOKED');
    await expectLater(env.api.get('/subscriptions/me', decode: asMap), throwsA(isA<ApiException>()));
    expect(ended, 'SESSION_REVOKED');
    expect(env.backend.calls('POST', '/auth/refresh'), isEmpty);
  });
}
