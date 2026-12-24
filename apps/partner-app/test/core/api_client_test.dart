import 'package:business_lunch_partner/core/network/api_client.dart';
import 'package:business_lunch_partner/core/network/api_exception.dart';
import 'package:business_lunch_partner/core/storage/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_adapter.dart';
import '../support/fake_backend.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

void main() {
  late TestEnv env;

  setUp(() async {
    env = TestEnv();
    await env.seed(signedIn: true);
  });

  test('sends the bearer token and the scanner device id; unwraps the envelope', () async {
    final name = await env.api.get('/partner/me', decode: (j) => asMap(j)['fullName']);
    expect(name, 'Elvin Quliyev');
    final call = env.backend.calls('GET', '/partner/me').single;
    expect(call.headers['Authorization'], 'Bearer access-1');
    expect(call.headers['X-Device-Id'], testDeviceId);
  });

  test('concurrent 401s share one refresh through the partner endpoint', () async {
    var refreshes = 0;
    env.backend.on('POST', '/partner/auth/refresh', (_) {
      refreshes++;
      return ok({'accessToken': 'access-2', 'refreshToken': 'refresh-2'});
    });
    env.backend.on(
      'GET',
      '/partner/branches',
      (r) => r.headers['Authorization'] == 'Bearer access-2' ? ok([Fx.branch()]) : apiError(401, 'INVALID_ACCESS_TOKEN'),
    );
    await Future.wait([for (var i = 0; i < 3; i++) env.api.get('/partner/branches', decode: asList)]);
    expect(refreshes, 1);
    expect((await TokenStorage(env.store).read())!.refreshToken, 'refresh-2');
  });

  test('a rejected refresh ends the session', () async {
    String? ended;
    env.api.onSessionEnded = (code) => ended = code;
    env.backend.error('GET', '/partner/branches', 401, 'INVALID_ACCESS_TOKEN');
    env.backend.error('POST', '/partner/auth/refresh', 401, 'INVALID_REFRESH_TOKEN');
    await expectLater(env.api.get('/partner/branches', decode: asList), throwsA(isA<ApiException>()));
    expect(ended, 'SESSION_EXPIRED');
    expect(await TokenStorage(env.store).read(), isNull);
  });

  test('offline becomes NO_INTERNET', () async {
    env.api.dio.httpClientAdapter = ThrowingAdapter();
    await expectLater(env.api.get('/partner/me', decode: asMap), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NO_INTERNET')));
  });
}
