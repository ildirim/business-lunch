/// Build-time configuration, supplied with `--dart-define` / `--dart-define-from-file`.
///
/// ```sh
/// flutter run --dart-define-from-file=config/dev.json
/// ```
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    this.connectTimeout = const Duration(seconds: 10),
    this.receiveTimeout = const Duration(seconds: 20),
  });

  factory AppConfig.fromEnvironment() {
    const config = AppConfig(
      environment: String.fromEnvironment('APP_ENV', defaultValue: 'development'),
      apiBaseUrl: String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:3000/api/v1'),
    );
    return config.validated();
  }

  final String environment;

  /// Versioned API root, e.g. `https://api.example.com/api/v1`.
  final String apiBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  bool get isProduction => environment == 'production';

  AppConfig validated() {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw StateError('API_BASE_URL must be an absolute URL, got "$apiBaseUrl"');
    }
    if (isProduction && uri.scheme != 'https') {
      throw StateError('API_BASE_URL must use https in production');
    }
    return this;
  }
}
