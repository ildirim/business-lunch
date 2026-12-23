import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'session_store.dart';

typedef Json = Map<String, dynamic>;

/// Talks to the API: unwraps the response envelope, attaches the access token and renews it.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.realm,
    required this.store,
    HttpClientAdapter? adapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: '$baseUrl/api/v1',
           connectTimeout: const Duration(seconds: 10),
           sendTimeout: const Duration(seconds: 15),
           receiveTimeout: const Duration(seconds: 15),
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  /// Path segment of the account type: `user` or `partner`.
  final String realm;
  final SessionStore store;
  final Dio _dio;

  /// Called when the server ends the session.
  void Function()? onSessionLost;

  String? _accessToken;
  Future<void>? _refreshing;

  Future<T> get<T>(String path, {Json? query}) => _authorized<T>('GET', path, query: query);

  Future<T> post<T>(String path, {Json? body}) => _authorized<T>('POST', path, body: body);

  /// Signs in or registers, and keeps the tokens.
  Future<void> openSession(String action, Json body) async =>
      _keep(await _send<Json>('POST', '/auth/$realm/$action', body: body));

  /// Returns false when nobody is signed in on this phone.
  Future<bool> restoreSession() async {
    if (await store.readRefreshToken() == null) return false;
    await _refresh();
    return true;
  }

  /// Signs out here even if the server cannot be told.
  Future<void> closeSession() async {
    try {
      await post<Object?>('/auth/logout');
    } on ApiException {
      // The session on the server then ends when its refresh token expires.
    } finally {
      await _forget();
    }
  }

  Future<T> _authorized<T>(String method, String path, {Json? query, Json? body}) async {
    try {
      return await _send<T>(method, path, query: query, body: body, token: _accessToken);
    } on ApiException catch (error) {
      if (error.status != 401) rethrow;
    }
    try {
      await _refresh();
    } on ApiException catch (error) {
      if (error.status == 401) onSessionLost?.call();
      rethrow;
    }
    return _send<T>(method, path, query: query, body: body, token: _accessToken);
  }

  /// Parallel requests that all meet an expired token share one refresh call.
  Future<void> _refresh() => _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<void> _doRefresh() async {
    final token = await store.readRefreshToken();
    if (token == null) {
      throw const ApiException('UNAUTHORIZED', 'Sign in again', status: 401);
    }
    try {
      await _keep(await _send<Json>('POST', '/auth/$realm/refresh', body: {'refreshToken': token}));
    } on ApiException catch (error) {
      if (error.status == 401) await _forget();
      rethrow;
    }
  }

  Future<void> _keep(Json tokens) async {
    await store.writeRefreshToken(tokens['refreshToken'] as String);
    _accessToken = tokens['accessToken'] as String;
  }

  Future<void> _forget() async {
    _accessToken = null;
    await store.clearRefreshToken();
  }

  Future<T> _send<T>(String method, String path, {Json? query, Json? body, String? token}) async {
    try {
      final response = await _dio.request<Json>(
        path,
        queryParameters: query,
        data: body,
        options: Options(
          method: method,
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      return response.data?['data'] as T;
    } on DioException catch (error) {
      throw _translate(error);
    }
  }

  ApiException _translate(DioException error) {
    final status = error.response?.statusCode;
    if (error.response?.data case {
      'error': {'code': final String code, 'message': final String message} && final Map body,
    }) {
      return ApiException(code, message, status: status, details: body['details']);
    }
    if (status != null) {
      return ApiException('HTTP_$status', 'Something went wrong. Try again later.', status: status);
    }
    return ApiException.network;
  }
}
