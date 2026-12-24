import 'dart:io';

import 'package:dio/dio.dart';

/// Every failed API call surfaces as an [ApiException] carrying the backend's stable error code.
class ApiException implements Exception {
  const ApiException({required this.statusCode, required this.code, required this.message, this.details, this.requestId});

  /// 0 when no HTTP response was received.
  final int statusCode;
  final String code;

  /// Backend message (English, for logs). User-facing text comes from [describeError].
  final String message;
  final Object? details;
  final String? requestId;

  bool get isNetworkError => statusCode == 0;

  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    final body = response?.data;
    if (body is Map && body['success'] == false && body['error'] is Map) {
      final err = body['error'] as Map;
      return ApiException(
        statusCode: response?.statusCode ?? 0,
        code: err['code']?.toString() ?? 'UNKNOWN_ERROR',
        message: err['message']?.toString() ?? 'Request failed',
        details: err['details'],
        requestId: body['requestId']?.toString(),
      );
    }
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(statusCode: 0, code: 'TIMEOUT', message: 'Request timed out');
      case DioExceptionType.connectionError:
        return const ApiException(statusCode: 0, code: 'NO_INTERNET', message: 'No connection');
      case DioExceptionType.cancel:
        return const ApiException(statusCode: 0, code: 'CANCELLED', message: 'Cancelled');
      default:
        if (error.error is SocketException) return const ApiException(statusCode: 0, code: 'NO_INTERNET', message: 'No connection');
        return ApiException(statusCode: response?.statusCode ?? 0, code: 'HTTP_ERROR', message: error.message ?? 'Request failed');
    }
  }

  @override
  String toString() => 'ApiException($statusCode, $code)';
}
