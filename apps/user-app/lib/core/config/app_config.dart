/// Build-time configuration, supplied with `--dart-define` / `--dart-define-from-file`.
///
/// ```sh
/// flutter run --dart-define-from-file=config/dev.json
/// ```
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    this.paymentGateway = 'hosted',
    this.connectTimeout = const Duration(seconds: 10),
    this.receiveTimeout = const Duration(seconds: 20),
  });

  factory AppConfig.fromEnvironment() {
    const config = AppConfig(
      environment: String.fromEnvironment('APP_ENV', defaultValue: 'development'),
      apiBaseUrl: String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:3000/api/v1'),
      paymentGateway: String.fromEnvironment('PAYMENT_GATEWAY', defaultValue: 'hosted'),
    );
    return config.validated();
  }

  final String environment;

  /// Versioned API root, e.g. `https://api.example.com/api/v1`.
  final String apiBaseUrl;

  /// `hosted`: open the provider's checkout page returned by the API (production).
  /// `sandbox`: development only; lets the tester make the API's sandbox gateway confirm or
  /// decline the payment through its signed webhook.
  final String paymentGateway;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  bool get isProduction => environment == 'production';
  bool get sandboxPayments => paymentGateway == 'sandbox' && !isProduction;

  AppConfig validated() {
    final uri = Uri.tryParse(apiBaseUrl);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw StateError('API_BASE_URL must be an absolute URL, got "$apiBaseUrl"');
    }
    if (isProduction && uri.scheme != 'https') {
      throw StateError('API_BASE_URL must use https in production');
    }
    if (paymentGateway != 'hosted' && paymentGateway != 'sandbox') {
      throw StateError('PAYMENT_GATEWAY must be "hosted" or "sandbox"');
    }
    return this;
  }
}
