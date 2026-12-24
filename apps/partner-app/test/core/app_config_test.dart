import 'package:business_lunch_partner/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rejects relative URLs', () {
    expect(() => const AppConfig(environment: 'development', apiBaseUrl: '/api/v1').validated(), throwsStateError);
  });

  test('requires https in production', () {
    expect(() => const AppConfig(environment: 'production', apiBaseUrl: 'http://api.example.com/api/v1').validated(), throwsStateError);
    expect(const AppConfig(environment: 'production', apiBaseUrl: 'https://api.example.com/api/v1').validated().isProduction, isTrue);
  });
}
