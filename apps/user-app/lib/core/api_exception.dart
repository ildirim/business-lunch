/// A failed API call. [code] is stable and safe to branch on; [message] is for people.
class ApiException implements Exception {
  const ApiException(this.code, this.message, {this.status, this.details});

  static const network = ApiException(
    'NETWORK_ERROR',
    'The server cannot be reached. Check your connection.',
  );

  final String code;
  final String message;
  final int? status;
  final Object? details;

  /// The server understood the request and said no, so repeating it does not help.
  bool get isRefusal => status != null && status! < 500;

  @override
  String toString() => message;
}
