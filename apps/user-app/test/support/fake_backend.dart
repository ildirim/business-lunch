import 'package:dio/dio.dart';

import 'fake_adapter.dart';

typedef Reply = ({int status, Object? body});
typedef RouteHandler = Reply Function(RequestOptions request);

Reply ok(Object? data, {int status = 200}) =>
    (status: status, body: {'success': true, 'data': data, 'requestId': 'req-test', 'timestamp': '2027-03-10T12:00:00.000Z'});

Reply apiError(int status, String code, {Object? details}) => (
  status: status,
  body: {
    'success': false,
    'error': {'code': code, 'message': code, 'details': ?details},
    'requestId': 'req-test',
  },
);

/// In-memory stand-in for the REST API: `on('GET', '/users/me', handler)`. Unmatched requests
/// answer 404 so a missing stub is obvious in the failing test.
class FakeBackend {
  FakeBackend() {
    adapter = FakeAdapter(_handle);
  }

  late final FakeAdapter adapter;
  final Map<String, RouteHandler> _routes = {};
  final List<RequestOptions> requests = [];

  void on(String method, String path, RouteHandler handler) => _routes['$method $path'] = handler;

  void reply(String method, String path, Object? data, {int status = 200}) => on(method, path, (_) => ok(data, status: status));

  void error(String method, String path, int status, String code, {Object? details}) => on(method, path, (_) => apiError(status, code, details: details));

  List<RequestOptions> calls(String method, String path) => requests.where((r) => r.method == method && r.path == path).toList();

  Reply _handle(RequestOptions options) {
    requests.add(options);
    final handler = _routes['${options.method} ${options.path}'];
    if (handler == null) return apiError(404, 'NOT_FOUND', details: '${options.method} ${options.path} not stubbed');
    return handler(options);
  }
}
