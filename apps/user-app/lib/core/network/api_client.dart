import 'dart:async';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../device/device_identity.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

typedef JsonDecoder<T> = T Function(Object? json);

/// Request option flags (passed through `Options.extra`).
abstract final class ApiFlags {
  /// Do not attach the access token (sign-in, registration, password reset).
  static const anonymous = 'anonymous';

  /// Attach `X-Device-Secret` to prove this is the bound device (QR generation).
  static const deviceProof = 'deviceProof';
}

/// Called when the session can no longer be used; `code` explains why (e.g. `SESSION_REVOKED`
/// when the account was bound to another device).
typedef SessionEndedHandler = void Function(String code);

/// HTTP client for the Business Lunch API:
///  * attaches the bearer token, `X-Device-Id` and (on request) `X-Device-Secret`;
///  * refreshes an expired access token once, shared by concurrent requests (refresh tokens are
///    single-use and rotated by the server);
///  * unwraps `{ success, data }` and turns every failure into an [ApiException].
class ApiClient {
  ApiClient({required AppConfig config, required this.tokens, required this.identity, required this.deviceCredentials, Dio? dio})
    : dio = dio ?? Dio(_options(config)) {
    _refreshDio = Dio(this.dio.options.copyWith());
    this.dio.interceptors.add(InterceptorsWrapper(onRequest: _onRequest, onError: _onError));
  }

  static BaseOptions _options(AppConfig config) => BaseOptions(
    baseUrl: config.apiBaseUrl,
    connectTimeout: config.connectTimeout,
    receiveTimeout: config.receiveTimeout,
    contentType: Headers.jsonContentType,
    responseType: ResponseType.json,
  );

  final Dio dio;
  late final Dio _refreshDio;
  final TokenStorage tokens;
  final DeviceIdentity identity;
  final DeviceCredentials deviceCredentials;
  SessionEndedHandler? onSessionEnded;
  Future<SessionTokens?>? _refreshing;

  /// Lets tests reuse the fake adapter for refresh calls.
  set refreshAdapter(HttpClientAdapter adapter) => _refreshDio.httpClientAdapter = adapter;

  Future<void> _onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.headers['X-Device-Id'] = await identity.getOrCreate();
    if (options.extra[ApiFlags.anonymous] != true) {
      final session = await tokens.read();
      if (session != null) options.headers['Authorization'] = 'Bearer ${session.accessToken}';
    }
    if (options.extra[ApiFlags.deviceProof] == true) {
      final secret = await deviceCredentials.currentSecret();
      if (secret != null) options.headers['X-Device-Secret'] = secret;
    }
    handler.next(options);
  }

  Future<void> _onError(DioException error, ErrorInterceptorHandler handler) async {
    final request = error.requestOptions;
    final unauthorized = error.response?.statusCode == 401;
    final wasAuthenticated = request.headers.containsKey('Authorization');
    if (!unauthorized || !wasAuthenticated || request.extra['retried'] == true) {
      return handler.next(error);
    }
    final code = ApiException.fromDio(error).code;
    // A revoked session cannot be refreshed: the account was bound elsewhere or signed out.
    final refreshed = code == 'SESSION_REVOKED' || code == 'ACCOUNT_INACTIVE' ? null : await _refreshOnce();
    if (refreshed == null) {
      await tokens.clear();
      onSessionEnded?.call(code == 'INVALID_ACCESS_TOKEN' ? 'SESSION_EXPIRED' : code);
      return handler.next(error);
    }
    try {
      request.extra['retried'] = true;
      request.headers['Authorization'] = 'Bearer ${refreshed.accessToken}';
      handler.resolve(await dio.fetch<Object?>(request));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<SessionTokens?> _refreshOnce() {
    return _refreshing ??= () async {
      try {
        final current = await tokens.read();
        if (current == null) return null;
        final response = await _refreshDio.post<Map<String, dynamic>>(
          '/auth/refresh',
          data: {'refreshToken': current.refreshToken},
          options: Options(headers: {'X-Device-Id': await identity.getOrCreate()}),
        );
        final data = response.data!['data'] as Map<String, dynamic>;
        final next = SessionTokens(accessToken: data['accessToken'] as String, refreshToken: data['refreshToken'] as String);
        await tokens.write(next);
        return next;
      } on DioException {
        return null;
      } finally {
        unawaited(Future<void>.delayed(Duration.zero, () => _refreshing = null));
      }
    }();
  }

  Future<T> get<T>(String path, {Map<String, dynamic>? query, required JsonDecoder<T> decode}) =>
      _send(() => dio.get<Object?>(path, queryParameters: _clean(query)), decode);

  Future<T> post<T>(
    String path, {
    Object? body,
    required JsonDecoder<T> decode,
    bool anonymous = false,
    bool deviceProof = false,
    Map<String, String>? headers,
  }) => _send(
    () => dio.post<Object?>(
      path,
      data: body ?? const <String, dynamic>{},
      options: Options(extra: {ApiFlags.anonymous: anonymous, ApiFlags.deviceProof: deviceProof}, headers: headers),
    ),
    decode,
  );

  Future<T> patch<T>(String path, {Object? body, required JsonDecoder<T> decode}) => _send(() => dio.patch<Object?>(path, data: body), decode);

  Future<void> delete(String path) => _send(() => dio.delete<Object?>(path), (_) {});

  Future<T> _send<T>(Future<Response<Object?>> Function() request, JsonDecoder<T> decode) async {
    try {
      final response = await request();
      final body = response.data;
      if (body is Map && body['success'] == true) return decode(body['data']);
      return decode(body);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  static Map<String, dynamic>? _clean(Map<String, dynamic>? query) {
    if (query == null) return null;
    return {
      for (final entry in query.entries)
        if (entry.value != null && entry.value != '') entry.key: entry.value is bool ? entry.value.toString() : entry.value,
    };
  }
}

/// Decoders for common payload shapes.
Map<String, dynamic> asMap(Object? json) => json! as Map<String, dynamic>;
List<Map<String, dynamic>> asList(Object? json) => (json! as List).cast<Map<String, dynamic>>();
