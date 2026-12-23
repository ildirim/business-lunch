import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:partner_app/core/api_client.dart';
import 'package:partner_app/core/session_store.dart';

class MemorySessionStore implements SessionStore {
  MemorySessionStore([this.refreshToken]);
  String? refreshToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;
  @override
  Future<void> writeRefreshToken(String token) async => refreshToken = token;
  @override
  Future<void> clearRefreshToken() async => refreshToken = null;
  @override
  Future<String> deviceId() async => 'test-device-0000001';
}

typedef Reply = (int status, Object? data);
typedef Handler = Reply Function(RequestOptions request);

Reply ok(Object? data) => (200, {'success': true, 'data': data});
Reply refuse(int status, String code, {Object? details}) => (
  status,
  {
    'success': false,
    'error': {'code': code, 'message': 'message of $code', 'details': details},
  },
);

/// Answers requests from [handler] and keeps them for inspection.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);
  final Handler handler;
  final requests = <RequestOptions>[];

  Iterable<RequestOptions> to(String path) => requests.where((r) => r.path == path);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, data) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiClient fakeClient(FakeAdapter adapter, SessionStore store) =>
    ApiClient(baseUrl: 'http://api.test', realm: 'partner', store: store, adapter: adapter);
