import 'package:business_lunch_partner/core/errors/error_messages.dart';
import 'package:business_lunch_partner/core/network/api_exception.dart';
import 'package:business_lunch_partner/l10n/generated/app_localizations_az.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l = AppLocalizationsAz();
  ApiException e(int status, String code, {Object? details}) => ApiException(statusCode: status, code: code, message: 'raw server text', details: details);

  test('every verification failure has an Azerbaijani message, never raw server text', () {
    final cases = {
      'QR_EXPIRED': l.errQR_EXPIRED,
      'QR_ALREADY_USED': l.errQR_ALREADY_USED,
      'QR_ALREADY_SCANNED': l.errQR_ALREADY_SCANNED,
      'QR_INVALID': l.errQR_INVALID,
      'SUBSCRIPTION_NOT_ACTIVE': l.errSUBSCRIPTION_NOT_ACTIVE,
      'MENU_NOT_IN_PLAN': l.errMENU_NOT_IN_PLAN,
      'QR_BRANCH_MISMATCH': l.errQR_BRANCH_MISMATCH,
      'DAILY_LIMIT_REACHED': l.errDAILY_LIMIT_REACHED,
      'LUNCH_NOT_AVAILABLE': l.errLUNCH_NOT_AVAILABLE,
      'BRANCH_NOT_AUTHORIZED': l.errBRANCH_NOT_AUTHORIZED,
      'MISSING_PERMISSION': l.errMISSING_PERMISSION,
      'VERIFICATION_EXPIRED': l.scanVerificationExpired,
      'SCANNER_DEVICE_NOT_AUTHORIZED': l.errSCANNER_DEVICE_NOT_AUTHORIZED,
    };
    cases.forEach((code, message) {
      final described = describeError(l, e(422, code)).message;
      expect(described, message, reason: code);
      expect(described, isNot(contains('raw server text')));
    });
  });

  test('outside the geofence includes the distance', () {
    expect(describeError(l, e(422, 'LOCATION_OUT_OF_RANGE', details: {'distanceMeters': 420})).message, l.errLOCATION_OUT_OF_RANGE('420 m'));
  });

  test('status fallbacks and network errors', () {
    expect(describeError(l, e(500, 'X')).message, l.errServer);
    expect(describeError(l, e(404, 'X')).message, l.errNotFound);
    expect(describeError(l, e(429, 'X')).message, l.errTooManyRequests);
    expect(describeError(l, e(0, 'NO_INTERNET')).message, l.errNoInternet);
    expect(describeError(l, e(0, 'TIMEOUT')).message, l.errTimeout);
    expect(describeError(l, StateError('stack trace here')).message, l.errUnknown);
  });
}
