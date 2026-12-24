import 'package:business_lunch_user/core/errors/error_messages.dart';
import 'package:business_lunch_user/core/location/location_service.dart';
import 'package:business_lunch_user/core/network/api_exception.dart';
import 'package:business_lunch_user/l10n/generated/app_localizations_az.dart';
import 'package:business_lunch_user/l10n/generated/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

ApiException api(int status, String code, {Object? details}) => ApiException(statusCode: status, code: code, message: 'raw backend text', details: details);

void main() {
  final az = AppLocalizationsAz();

  test('backend codes map to Azerbaijani messages, never the raw text', () {
    final cases = {
      api(403, 'MENU_NOT_IN_PLAN'): az.errorMenuNotInPlan,
      api(403, 'NO_ACTIVE_SUBSCRIPTION'): az.errorNoActiveSubscription,
      api(422, 'DAILY_LIMIT_REACHED'): az.errorDailyLimit,
      api(410, 'QR_EXPIRED'): az.errorQrExpired,
      api(403, 'DEVICE_NOT_VERIFIED'): az.errorDeviceNotVerified,
      api(401, 'INVALID_CREDENTIALS'): az.errorInvalidCredentials,
      api(422, 'PROMO_EXPIRED'): az.promoExpired,
      api(0, 'NO_INTERNET'): az.errorNoInternet,
      api(0, 'TIMEOUT'): az.errorTimeout,
    };
    cases.forEach((error, expected) {
      final message = describeError(az, error).message;
      expect(message, expected, reason: error.code);
      expect(message, isNot(contains('raw backend text')));
    });
  });

  test('unknown codes fall back by HTTP status', () {
    expect(describeError(az, api(401, 'X')).message, az.errorUnauthorized);
    expect(describeError(az, api(403, 'X')).message, az.errorForbidden);
    expect(describeError(az, api(404, 'X')).message, az.errorNotFound);
    expect(describeError(az, api(409, 'X')).message, az.errorConflict);
    expect(describeError(az, api(422, 'X')).message, az.errorValidation);
    expect(describeError(az, api(429, 'X')).message, az.errorTooManyRequests);
    expect(describeError(az, api(500, 'X')).message, az.errorServer);
    expect(describeError(az, StateError('boom')).message, az.errorUnknown);
  });

  test('too far includes the measured distance', () {
    final message = describeError(az, api(422, 'LOCATION_OUT_OF_RANGE', details: {'distanceMeters': 251.4})).message;
    expect(message, contains('251 m'));
    expect(message, contains('200'));
  });

  test('location failures map to messages with the right settings action', () {
    expect(describeError(az, const LocationFailure(LocationFailureKind.serviceDisabled)).action, ErrorAction.openLocationSettings);
    expect(describeError(az, const LocationFailure(LocationFailureKind.permissionDeniedForever)).action, ErrorAction.openAppSettings);
    expect(describeError(az, const LocationFailure(LocationFailureKind.permissionDenied)).message, az.locationDenied);
    expect(describeError(az, const LocationFailure(LocationFailureKind.accuracyTooLow)).message, az.locationAccuracy);
    expect(describeError(az, const LocationFailure(LocationFailureKind.unavailable)).message, az.locationUnavailable);
  });

  test('plan-related errors offer choosing a plan', () {
    expect(describeError(az, api(403, 'MENU_NOT_IN_PLAN')).action, ErrorAction.choosePlan);
    expect(describeError(az, api(403, 'NO_ACTIVE_SUBSCRIPTION')).action, ErrorAction.choosePlan);
  });

  test('English is prepared too', () {
    expect(describeError(AppLocalizationsEn(), api(422, 'DAILY_LIMIT_REACHED')).message, "You have used today's lunch.");
  });
}
