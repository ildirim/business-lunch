import '../l10n/l10n.dart';
import '../location/location_service.dart';
import '../network/api_exception.dart';

enum ErrorAction { retry, openAppSettings, openLocationSettings, signIn, none }

/// A user-facing error: a localized message (never raw backend text) plus a suggested action.
class UserError {
  const UserError(this.message, {this.action = ErrorAction.retry, this.code});
  final String message;
  final ErrorAction action;
  final String? code;
}

/// Central mapping from backend error codes, network failures and location failures to
/// localized messages. Internal details (stack traces, server text) are never shown.
UserError describeError(AppLocalizations l, Object error) {
  if (error is LocationFailure) {
    return switch (error.kind) {
      LocationFailureKind.serviceDisabled => UserError(l.locationDisabled, action: ErrorAction.openLocationSettings, code: 'LOCATION_SERVICE_DISABLED'),
      LocationFailureKind.permissionDenied => UserError(l.locationDenied, code: 'LOCATION_PERMISSION_DENIED'),
      LocationFailureKind.permissionDeniedForever => UserError(
        l.locationDeniedForever,
        action: ErrorAction.openAppSettings,
        code: 'LOCATION_PERMISSION_DENIED',
      ),
      LocationFailureKind.unavailable => UserError(l.locationUnavailable, code: 'LOCATION_UNAVAILABLE'),
      LocationFailureKind.accuracyTooLow => UserError(l.locationAccuracy, code: 'LOCATION_ACCURACY_TOO_LOW'),
    };
  }
  if (error is! ApiException) return UserError(l.errUnknown);
  final code = error.code;

  final String? byCode = switch (code) {
    'NO_INTERNET' => l.errNoInternet,
    'TIMEOUT' => l.errTimeout,
    'QR_EXPIRED' => l.errQR_EXPIRED,
    'QR_ALREADY_USED' => l.errQR_ALREADY_USED,
    'QR_ALREADY_SCANNED' => l.errQR_ALREADY_SCANNED,
    'QR_INVALID' => l.errQR_INVALID,
    'QR_REVOKED' => l.errQR_REVOKED,
    'QR_FAILED' => l.errQR_FAILED,
    'QR_BRANCH_MISMATCH' => l.errQR_BRANCH_MISMATCH,
    'VERIFICATION_EXPIRED' => l.scanVerificationExpired,
    'INVALID_VERIFICATION' => l.errINVALID_VERIFICATION,
    'REDEMPTION_IN_PROGRESS' => l.errREDEMPTION_IN_PROGRESS,
    'SUBSCRIPTION_NOT_ACTIVE' || 'NO_ACTIVE_SUBSCRIPTION' => l.errSUBSCRIPTION_NOT_ACTIVE,
    'MENU_NOT_IN_PLAN' => l.errMENU_NOT_IN_PLAN,
    'BRANCH_NOT_AUTHORIZED' || 'BRANCH_NOT_FOUND' => l.errBRANCH_NOT_AUTHORIZED,
    'SCANNER_DEVICE_NOT_AUTHORIZED' => l.errSCANNER_DEVICE_NOT_AUTHORIZED,
    'STAFF_ACCESS_DISABLED' => l.errSTAFF_ACCESS_DISABLED,
    'LOCATION_OUT_OF_RANGE' => l.errLOCATION_OUT_OF_RANGE(l.distance(_distance(error.details) ?? 0)),
    'LOCATION_MOCKED' => l.errLOCATION_MOCKED,
    'LOCATION_ACCURACY_TOO_LOW' || 'LOCATION_ACCURACY_INVALID' => l.errLOCATION_ACCURACY,
    'LOCATION_STALE' => l.errLOCATION_STALE,
    'LOCATION_TIMESTAMP_IN_FUTURE' || 'LOCATION_IMPOSSIBLE_TRAVEL' => l.errLOCATION_REJECTED,
    'DAILY_LIMIT_REACHED' => l.errDAILY_LIMIT_REACHED,
    'MONTHLY_LIMIT_REACHED' => l.errMONTHLY_LIMIT_REACHED,
    'TOTAL_LIMIT_REACHED' => l.errTOTAL_LIMIT_REACHED,
    'LUNCH_NOT_AVAILABLE' => l.errLUNCH_NOT_AVAILABLE,
    'CUSTOMER_INACTIVE' => l.errCUSTOMER_INACTIVE,
    'INVALID_CREDENTIALS' => l.errINVALID_CREDENTIALS,
    'INVALID_RESET_TOKEN' => l.errINVALID_RESET_TOKEN,
    'MISSING_PERMISSION' || 'FORBIDDEN' => l.errMISSING_PERMISSION,
    'SESSION_REVOKED' => l.noticeSessionRevoked,
    'ACCOUNT_INACTIVE' => l.noticeAccountInactive,
    'TOO_MANY_REQUESTS' => l.errTooManyRequests,
    _ => null,
  };

  final action = switch (code) {
    'SCANNER_DEVICE_NOT_AUTHORIZED' || 'SESSION_REVOKED' || 'ACCOUNT_INACTIVE' || 'INVALID_ACCESS_TOKEN' => ErrorAction.signIn,
    'QR_ALREADY_USED' ||
    'QR_INVALID' ||
    'MENU_NOT_IN_PLAN' ||
    'SUBSCRIPTION_NOT_ACTIVE' ||
    'DAILY_LIMIT_REACHED' ||
    'MONTHLY_LIMIT_REACHED' ||
    'TOTAL_LIMIT_REACHED' ||
    'QR_BRANCH_MISMATCH' ||
    'BRANCH_NOT_AUTHORIZED' ||
    'MISSING_PERMISSION' ||
    'CUSTOMER_INACTIVE' ||
    'LOCATION_MOCKED' => ErrorAction.none,
    _ => ErrorAction.retry,
  };

  final message =
      byCode ??
      switch (error.statusCode) {
        401 => l.errUnauthorized,
        403 => l.errForbidden,
        404 => l.errNotFound,
        409 => l.errConflict,
        400 || 422 => l.errValidation,
        429 => l.errTooManyRequests,
        >= 500 => l.errServer,
        _ => l.errUnknown,
      };
  return UserError(message, action: action, code: code);
}

num? _distance(Object? details) {
  if (details is Map && details['distanceMeters'] is num) return details['distanceMeters'] as num;
  return null;
}
