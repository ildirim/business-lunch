import '../l10n/l10n.dart';
import '../location/location_service.dart';
import '../network/api_exception.dart';

/// What the UI can offer next to an error message.
enum ErrorAction { retry, openAppSettings, openLocationSettings, choosePlan, confirmDevice, signIn, none }

/// A user-facing error: a localized message (never raw backend text) plus a suggested action.
class UserError {
  const UserError(this.message, {this.action = ErrorAction.retry, this.code});
  final String message;
  final ErrorAction action;
  final String? code;
}

/// Central mapping from backend error codes, network failures and location failures to
/// localized messages. Every screen goes through this function.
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
  if (error is! ApiException) return UserError(l.errorUnknown);

  final code = error.code;
  String? byCode = switch (code) {
    'NO_INTERNET' => l.errorNoInternet,
    'TIMEOUT' => l.errorTimeout,
    'INVALID_CREDENTIALS' => l.errorInvalidCredentials,
    'ACCOUNT_EXISTS' => l.errorAccountExists,
    'INVALID_INVITATION' => l.errorInvalidInvitation,
    'COMPANY_NOT_ACTIVE' => l.errorCompanyInactive,
    'ALREADY_COMPANY_MEMBER' => l.errorAlreadyMember,
    'REAUTHENTICATION_FAILED' => l.errorReauthFailed,
    'INVALID_RESET_TOKEN' => l.errorInvalidResetToken,
    'INVALID_VERIFICATION_CODE' => l.errorInvalidVerificationCode,
    'ALREADY_VERIFIED' => l.errorAlreadyVerified,
    'TOO_MANY_VERIFICATION_REQUESTS' => l.errorTooManyCodes,
    'TOO_MANY_REQUESTS' => l.errorTooManyRequests,
    'SESSION_REVOKED' => l.noticeSessionRevoked,
    'ACCOUNT_INACTIVE' => l.noticeAccountInactive,
    'DEVICE_NOT_VERIFIED' => l.errorDeviceNotVerified,
    'NO_ACTIVE_SUBSCRIPTION' || 'SUBSCRIPTION_NOT_ACTIVE' => l.errorNoActiveSubscription,
    'MENU_NOT_IN_PLAN' => l.errorMenuNotInPlan,
    'MENU_NOT_AT_BRANCH' => l.errorMenuNotAtBranch,
    'LUNCH_NOT_AVAILABLE' => l.errorLunchNotAvailable,
    'DAILY_LIMIT_REACHED' => l.errorDailyLimit,
    'MONTHLY_LIMIT_REACHED' => l.errorMonthlyLimit,
    'TOTAL_LIMIT_REACHED' => l.errorTotalLimit,
    'QR_EXPIRED' => l.errorQrExpired,
    'LOCATION_OUT_OF_RANGE' => l.locationTooFar(l.distance(_distance(error.details) ?? 0)),
    'LOCATION_MOCKED' => l.locationMocked,
    'LOCATION_ACCURACY_TOO_LOW' || 'LOCATION_ACCURACY_INVALID' => l.locationAccuracy,
    'LOCATION_STALE' => l.locationStale,
    'LOCATION_TIMESTAMP_IN_FUTURE' || 'LOCATION_IMPOSSIBLE_TRAVEL' => l.locationRejected,
    'SUBSCRIPTION_ALREADY_ACTIVE' => l.errorSubscriptionActive,
    'PLAN_NOT_AVAILABLE' || 'PLAN_NOT_FOUND' => l.errorPlanNotAvailable,
    'COMPANY_BILLING_NOT_CONFIGURED' => l.errorCompanyBilling,
    'PAYMENT_PROVIDER_ERROR' => l.errorPaymentProvider,
    'NO_PENDING_PURCHASE' => l.errorNoPendingPurchase,
    'EMAIL_LOCKED_BY_COMPANY' => l.errorEmailLocked,
    _ => code.startsWith('PROMO_') ? promoMessage(l, code) : null,
  };

  final action = switch (code) {
    'LOCATION_OUT_OF_RANGE' || 'NO_INTERNET' || 'TIMEOUT' || 'LOCATION_STALE' || 'LOCATION_ACCURACY_TOO_LOW' => ErrorAction.retry,
    'NO_ACTIVE_SUBSCRIPTION' || 'SUBSCRIPTION_NOT_ACTIVE' || 'MENU_NOT_IN_PLAN' || 'TOTAL_LIMIT_REACHED' => ErrorAction.choosePlan,
    'DEVICE_NOT_VERIFIED' => ErrorAction.confirmDevice,
    'SESSION_REVOKED' || 'ACCOUNT_INACTIVE' || 'INVALID_ACCESS_TOKEN' => ErrorAction.signIn,
    'DAILY_LIMIT_REACHED' || 'MONTHLY_LIMIT_REACHED' || 'MENU_NOT_AT_BRANCH' || 'LOCATION_MOCKED' => ErrorAction.none,
    _ => ErrorAction.retry,
  };

  byCode ??= switch (error.statusCode) {
    401 => l.errorUnauthorized,
    403 => l.errorForbidden,
    404 => l.errorNotFound,
    409 => l.errorConflict,
    400 || 422 => l.errorValidation,
    429 => l.errorTooManyRequests,
    >= 500 => l.errorServer,
    _ => l.errorUnknown,
  };
  return UserError(byCode, action: action, code: code);
}

String promoMessage(AppLocalizations l, String code) => switch (code) {
  'PROMO_NOT_FOUND' || 'PROMO_CODE_NOT_FOUND' => l.promoNotFound,
  'PROMO_INACTIVE' => l.promoInactive,
  'PROMO_NOT_STARTED' => l.promoNotStarted,
  'PROMO_EXPIRED' => l.promoExpired,
  'PROMO_NOT_APPLICABLE_TO_PLAN' => l.promoNotApplicable,
  'PROMO_CURRENCY_MISMATCH' => l.promoCurrency,
  'PROMO_MIN_PURCHASE_NOT_MET' => l.promoMinPurchase,
  'PROMO_USAGE_LIMIT_REACHED' => l.promoUsageLimit,
  'PROMO_USER_LIMIT_REACHED' => l.promoUserLimit,
  _ => l.promoNotApplicable,
};

num? _distance(Object? details) {
  if (details is Map && details['distanceMeters'] is num) return details['distanceMeters'] as num;
  return null;
}
