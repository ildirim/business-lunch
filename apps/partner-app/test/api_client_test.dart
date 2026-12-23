import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partner_app/core/api_exception.dart';
import 'package:partner_app/core/money.dart';

import 'fake_api.dart';

void main() {
  test('renews an expired token once for parallel requests and stores the new one', () async {
    final store = MemorySessionStore('old-refresh');
    final adapter = FakeAdapter((request) {
      if (request.path == '/auth/partner/refresh') {
        return ok({'accessToken': 'new', 'refreshToken': 'new-refresh'});
      }
      return request.headers['Authorization'] == 'Bearer new'
          ? ok(request.path)
          : refuse(401, 'INVALID_TOKEN');
    });
    final api = fakeClient(adapter, store);

    expect(await Future.wait([api.get<String>('/a'), api.get<String>('/b')]), ['/a', '/b']);
    expect(adapter.to('/auth/partner/refresh'), hasLength(1));
    expect(adapter.to('/auth/partner/refresh').single.data, {'refreshToken': 'old-refresh'});
    expect(store.refreshToken, 'new-refresh');
  });

  test('ends the session when the server refuses the refresh', () async {
    final store = MemorySessionStore('revoked');
    var lost = 0;
    final api = fakeClient(FakeAdapter((_) => refuse(401, 'SESSION_REVOKED')), store)
      ..onSessionLost = () => lost++;

    await expectLater(api.get<Object?>('/a'), throwsA(isA<ApiException>()));
    expect(lost, 1);
    expect(store.refreshToken, isNull);
  });

  test('keeps the session when the network fails', () async {
    final store = MemorySessionStore('kept');
    final api = fakeClient(
      FakeAdapter(
        (request) => throw DioException.connectionError(requestOptions: request, reason: 'x'),
      ),
      store,
    );
    await expectLater(
      api.restoreSession(),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NETWORK_ERROR')),
    );
    expect(store.refreshToken, 'kept');
  });

  test('formats minor units', () {
    expect(formatMoney(1250, 'USD'), '12.50 USD');
    expect(formatMoney(5, 'USD'), '0.05 USD');
    expect(formatMoney(500, 'JPY'), '500 JPY');
    expect(formatMoney(1234, 'KWD'), '1.234 KWD');
  });
}
