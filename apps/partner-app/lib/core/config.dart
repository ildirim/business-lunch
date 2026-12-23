import 'package:flutter/foundation.dart';

/// Build-time settings, passed with `--dart-define-from-file=config/dev.json`.
class AppConfig {
  const AppConfig({required this.apiBaseUrl});

  /// Refuses to start a misconfigured build instead of failing on the first request.
  factory AppConfig.fromEnvironment() {
    const url = String.fromEnvironment('API_BASE_URL');
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw StateError('API_BASE_URL is missing. See the README of this app.');
    }
    if (kReleaseMode && uri.scheme != 'https') {
      throw StateError('Release builds need an https API_BASE_URL.');
    }
    return const AppConfig(apiBaseUrl: url);
  }

  /// Origin of the API without a path, e.g. https://api.example.com
  final String apiBaseUrl;
}
