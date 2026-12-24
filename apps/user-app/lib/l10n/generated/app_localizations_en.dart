// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Business Lunch';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonUnlimited => 'Unlimited';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonOpenSettings => 'Open settings';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonLoadMore => 'Load more';

  @override
  String get commonNothingHere => 'Nothing here yet';

  @override
  String get navHome => 'Home';

  @override
  String get navDiscover => 'Restaurants';

  @override
  String get navPlans => 'Subscription';

  @override
  String get navHistory => 'History';

  @override
  String get navProfile => 'Profile';

  @override
  String get onboardingTitle1 => 'Lunch every workday';

  @override
  String get onboardingBody1 => 'One subscription, lunch at partner restaurants.';

  @override
  String get onboardingTitle2 => 'Restaurants near you';

  @override
  String get onboardingBody2 => 'Find the menus included in your plan on the map.';

  @override
  String get onboardingTitle3 => 'Pay with a QR code';

  @override
  String get onboardingBody3 => 'Show the QR code at the restaurant and the cashier scans it.';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Sign in to your account';

  @override
  String get loginIdentifierLabel => 'Email or phone';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginForgot => 'Forgot password?';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get loginCreateAccount => 'Create one';

  @override
  String get registerTitle => 'Create account';

  @override
  String get registerTypePersonal => 'Personal';

  @override
  String get registerTypeCorporate => 'Corporate';

  @override
  String get registerCorporateHint => 'Enter the invitation code your company sent to your email. It only works with that email address.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phoneHint => '+994501234567';

  @override
  String get emailLabel => 'Email';

  @override
  String get invitationCodeLabel => 'Invitation code';

  @override
  String get passwordHint => 'At least 10 characters with letters and digits';

  @override
  String get confirmPasswordLabel => 'Repeat password';

  @override
  String get registerButton => 'Create account';

  @override
  String get registerHaveAccount => 'Already have an account?';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotBody => 'Enter your email or phone. If an account exists, we will send a reset code.';

  @override
  String get forgotSend => 'Send code';

  @override
  String get forgotHaveCode => 'I have a code';

  @override
  String get resetTitle => 'New password';

  @override
  String get resetCodeLabel => 'Reset code';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get resetButton => 'Change password';

  @override
  String get resetDone => 'Password changed. Sign in with your new password.';

  @override
  String get verifyTitle => 'Verification';

  @override
  String get verifyEmail => 'Verify email';

  @override
  String get verifyPhone => 'Verify phone';

  @override
  String verifyCodeSent(String destination) {
    return 'We sent a code to $destination';
  }

  @override
  String get verifyCodeLabel => '6-digit code';

  @override
  String get verifySendCode => 'Send code';

  @override
  String get verified => 'Verified';

  @override
  String get notVerified => 'Not verified';

  @override
  String get verifySuccess => 'Verified successfully';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationEmail => 'Enter a valid email';

  @override
  String get validationPhone => 'Use the international format: +994…';

  @override
  String get validationPassword => 'At least 10 characters with letters and digits';

  @override
  String get validationPasswordMismatch => 'Passwords do not match';

  @override
  String get validationInvitationCode => 'The code has 10 characters';

  @override
  String get validationCode => 'Enter the 6-digit code';

  @override
  String get deviceTitle => 'Confirm this device';

  @override
  String get deviceBody => 'For security, your account can be active on one device only. Continuing signs you out on all other devices.';

  @override
  String get deviceWhy => 'This prevents your QR codes from being used on someone else’s phone.';

  @override
  String get deviceBindButton => 'Use this device';

  @override
  String get deviceSignOutInstead => 'Sign out instead';

  @override
  String get noticeSessionRevoked => 'Your account was activated on another device, so you were signed out here.';

  @override
  String get noticeSessionExpired => 'Your session expired. Please sign in again.';

  @override
  String get noticeAccountInactive => 'Your account has been deactivated. Please contact support.';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeNoSubscriptionTitle => 'No active subscription';

  @override
  String get homeNoSubscriptionBody => 'Choose a plan to start having lunch.';

  @override
  String get homeChoosePlan => 'Choose a plan';

  @override
  String homeValidUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get homeRemainingToday => 'Today';

  @override
  String get homeRemainingMonth => 'This month';

  @override
  String get homeRemainingTotal => 'Total';

  @override
  String get homeLunchesLeft => 'Lunches left';

  @override
  String get homeTodayAvailability => 'Today\'s lunch';

  @override
  String homeServingNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restaurants are serving lunch now',
      one: '1 restaurant is serving lunch now',
      zero: 'No included lunch is being served right now',
    );
    return '$_temp0';
  }

  @override
  String get homeNoLunchToday => 'You have used today’s lunch';

  @override
  String get homeGetLunch => 'Get lunch QR';

  @override
  String get homeNearby => 'Nearby';

  @override
  String get homeRecommended => 'Recommended for you';

  @override
  String get homeRecommendedHint => 'Included in your plan and serving lunch now';

  @override
  String get homeRecent => 'Recently visited';

  @override
  String get homePendingPayment => 'Payment pending';

  @override
  String get homeLocationOff => 'Allow location to see restaurants near you.';

  @override
  String get discoverTitle => 'Restaurants';

  @override
  String get discoverSearchHint => 'Restaurant name';

  @override
  String get discoverList => 'List';

  @override
  String get discoverMap => 'Map';

  @override
  String get discoverEligibleOnly => 'In my plan';

  @override
  String get discoverAvailableNow => 'Serving now';

  @override
  String get discoverSort => 'Sort';

  @override
  String get discoverSortDistance => 'By distance';

  @override
  String get discoverSortName => 'By name';

  @override
  String discoverRadius(String km) {
    return 'Radius: $km km';
  }

  @override
  String get discoverAreaNearMe => 'Near me';

  @override
  String get discoverAreaCity => 'City';

  @override
  String get discoverAreaMap => 'Area selected on map';

  @override
  String get discoverSearchThisArea => 'Search this area';

  @override
  String get discoverCityHint => 'e.g. Baku';

  @override
  String get discoverEmpty => 'No restaurants found';

  @override
  String get discoverEmptyBody => 'Change the filters or widen the radius.';

  @override
  String distanceMeters(String meters) {
    return '$meters m';
  }

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String eligibleMenus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count menus in your plan',
      one: '1 menu in your plan',
      zero: 'No menus in your plan',
    );
    return '$_temp0';
  }

  @override
  String get servingNow => 'Serving lunch now';

  @override
  String get notServingNow => 'Not serving lunch now';

  @override
  String branchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count branches', one: '1 branch');
    return '$_temp0';
  }

  @override
  String lunchHours(String start, String end) {
    return 'Lunch: $start–$end';
  }

  @override
  String get restaurantBranches => 'Branches';

  @override
  String get branchOpeningHours => 'Opening hours';

  @override
  String get branchMenus => 'Lunch menus';

  @override
  String get branchNoMenus => 'This branch has no lunch menus yet';

  @override
  String get branchNoLunch => 'This branch is not serving lunch';

  @override
  String get menuIncluded => 'Included in your plan';

  @override
  String get menuUpgradeRequired => 'Upgrade required';

  @override
  String get menuSubscriptionRequired => 'Subscription required';

  @override
  String get menuUnavailable => 'Currently unavailable';

  @override
  String get reasonRestaurantInactive => 'The restaurant is temporarily unavailable';

  @override
  String get reasonBranchInactive => 'The branch is closed';

  @override
  String get reasonLunchNotOffered => 'The branch is not serving lunch';

  @override
  String get reasonMenuInactive => 'The menu is not active';

  @override
  String get reasonNotYetValid => 'The menu has not started yet';

  @override
  String get reasonExpired => 'The menu has ended';

  @override
  String get reasonNotServedToday => 'Not served today';

  @override
  String get reasonOutsideHours => 'Outside lunch hours';

  @override
  String get menuItems => 'What\'s included';

  @override
  String get menuRegularPrice => 'Value';

  @override
  String menuServedOn(String days, String start, String end) {
    return 'Served $days, $start–$end';
  }

  @override
  String get menuGetQr => 'Get QR for this menu';

  @override
  String menuNotIncludedExplanation(String plan) {
    return 'This menu is not part of your \"$plan\" plan. Switch to one of the plans below to get it.';
  }

  @override
  String get menuNoSubscriptionExplanation => 'Subscribe to a plan that includes this menu to get lunch here.';

  @override
  String get menuUpgradeOptions => 'Plans that include this menu';

  @override
  String get menuNoUpgradeOptions => 'No plan on sale currently includes this menu.';

  @override
  String get menuSelect => 'Choose a menu';

  @override
  String get weekdayShort1 => 'Mon';

  @override
  String get weekdayShort2 => 'Tue';

  @override
  String get weekdayShort3 => 'Wed';

  @override
  String get weekdayShort4 => 'Thu';

  @override
  String get weekdayShort5 => 'Fri';

  @override
  String get weekdayShort6 => 'Sat';

  @override
  String get weekdayShort7 => 'Sun';

  @override
  String get everyDay => 'Every day';

  @override
  String get qrTitle => 'Lunch QR code';

  @override
  String get qrLocating => 'Checking your location…';

  @override
  String get qrGenerating => 'Creating a secure code…';

  @override
  String get qrShowToStaff => 'Show this code to the cashier';

  @override
  String qrExpiresIn(int seconds) {
    return 'Valid for $seconds s';
  }

  @override
  String get qrExpired => 'This code has expired';

  @override
  String get qrGenerateAgain => 'Generate a new code';

  @override
  String get qrAutoRefreshed => 'Code refreshed automatically';

  @override
  String get qrRefreshLimitReached => 'Codes are not refreshed indefinitely. Generate a new one when you are ready.';

  @override
  String get qrScanned => 'The cashier is confirming…';

  @override
  String get qrRedeemedTitle => 'Enjoy your lunch!';

  @override
  String get qrRedeemedBody => 'Your lunch has been recorded.';

  @override
  String get qrSecurityNote => 'The code is valid for 30 seconds, works once and only at this branch.';

  @override
  String get qrDone => 'Done';

  @override
  String get qrPreparing => 'Preparing';

  @override
  String get locationDisabled => 'Location services are off. Turn on GPS.';

  @override
  String get locationDenied => 'Location permission was denied. We need to confirm you are at the restaurant.';

  @override
  String get locationDeniedForever => 'Location permission is blocked. Allow it in the app settings.';

  @override
  String get locationUnavailable => 'Your location could not be determined. Move to an open area and try again.';

  @override
  String get locationAccuracy => 'Your location is not precise enough. Wait a moment and try again.';

  @override
  String locationTooFar(String distance) {
    return 'You are too far from the restaurant ($distance). You need to be within 200 meters of the branch.';
  }

  @override
  String get locationMocked => 'A simulated location was detected. Turn off location spoofing apps.';

  @override
  String get locationStale => 'Your location is out of date. Try again.';

  @override
  String get locationRejected => 'Your location could not be verified. Check your device clock and GPS.';

  @override
  String get errorNoInternet => 'No internet connection. Check your connection.';

  @override
  String get errorTimeout => 'The server is taking too long. Try again shortly.';

  @override
  String get errorServer => 'Something went wrong on our side. Please try again later.';

  @override
  String get errorUnauthorized => 'Please sign in again.';

  @override
  String get errorForbidden => 'You are not allowed to do this.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorConflict => 'This was already done.';

  @override
  String get errorValidation => 'Please check the information you entered.';

  @override
  String get errorTooManyRequests => 'Too many attempts. Wait a minute.';

  @override
  String get errorUnknown => 'Something unexpected happened.';

  @override
  String get errorInvalidCredentials => 'Wrong email/phone or password.';

  @override
  String get errorAccountExists => 'An account with this email or phone already exists.';

  @override
  String get errorInvalidInvitation => 'The invitation code is invalid, expired or was issued for another email.';

  @override
  String get errorCompanyInactive => 'The company account is not active.';

  @override
  String get errorAlreadyMember => 'You are already a member of a company.';

  @override
  String get errorDeviceNotVerified => 'This device is not confirmed for your account. Confirm it again.';

  @override
  String get errorReauthFailed => 'The password is incorrect.';

  @override
  String get errorNoActiveSubscription => 'You have no active subscription, or it has expired.';

  @override
  String get errorMenuNotInPlan => 'Your subscription does not include this menu.';

  @override
  String get errorMenuNotAtBranch => 'This menu is not served at the selected branch.';

  @override
  String get errorLunchNotAvailable => 'This lunch is not available right now.';

  @override
  String get errorDailyLimit => 'You have used today\'s lunch.';

  @override
  String get errorMonthlyLimit => 'You have reached this month\'s lunch limit.';

  @override
  String get errorTotalLimit => 'You have used all lunches of this subscription.';

  @override
  String get errorQrExpired => 'The QR code expired. Generate a new one.';

  @override
  String get errorSubscriptionActive => 'You already have an active subscription.';

  @override
  String get errorPlanNotAvailable => 'This plan is not available for purchase.';

  @override
  String get errorCompanyBilling => 'Your company\'s billing is not set up yet. Contact your company administrator.';

  @override
  String get errorInvalidResetToken => 'The reset code is invalid or has expired.';

  @override
  String get errorInvalidVerificationCode => 'The code is invalid or has expired.';

  @override
  String get errorAlreadyVerified => 'Already verified.';

  @override
  String get errorTooManyCodes => 'Too many codes requested. Try again later.';

  @override
  String get errorPaymentProvider => 'The payment service is unavailable. You were not charged; please try again.';

  @override
  String get errorNoPendingPurchase => 'There is no purchase waiting for payment.';

  @override
  String get errorEmailLocked => 'Company members cannot change their email.';

  @override
  String get promoNotFound => 'This promo code does not exist.';

  @override
  String get promoInactive => 'This promo code is not active.';

  @override
  String get promoNotStarted => 'This promo code is not valid yet.';

  @override
  String get promoExpired => 'This promo code has expired.';

  @override
  String get promoNotApplicable => 'This promo code does not apply to this plan.';

  @override
  String get promoCurrency => 'This promo code does not apply to this currency.';

  @override
  String get promoMinPurchase => 'The plan price is below the minimum for this code.';

  @override
  String get promoUsageLimit => 'This promo code has been fully used.';

  @override
  String get promoUserLimit => 'You have already used this promo code.';

  @override
  String get plansTitle => 'Subscription';

  @override
  String get plansMySubscription => 'My subscription';

  @override
  String get plansAvailable => 'Plans';

  @override
  String get plansCompare => 'Compare';

  @override
  String get plansCompareHint => 'Select at least two plans to compare';

  @override
  String plansDuration(int months) {
    String _temp0 = intl.Intl.pluralLogic(months, locale: localeName, other: '$months months', one: '1 month');
    return '$_temp0';
  }

  @override
  String get plansLimitDaily => 'Per day';

  @override
  String get plansLimitMonthly => 'Per month';

  @override
  String get plansLimitTotal => 'Total';

  @override
  String get plansLunchLimits => 'Lunch limits';

  @override
  String plansMenuCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count menus', one: '1 menu');
    return '$_temp0';
  }

  @override
  String get plansIncludedMenus => 'Included restaurants and menus';

  @override
  String get plansBuy => 'Get this plan';

  @override
  String get plansEmpty => 'No plans on sale right now';

  @override
  String get plansPrice => 'Price';

  @override
  String get plansDurationLabel => 'Duration';

  @override
  String get plansRestaurants => 'Restaurants';

  @override
  String get plansCurrent => 'Current plan';

  @override
  String get checkoutTitle => 'Confirm purchase';

  @override
  String get checkoutPromoLabel => 'Promo code';

  @override
  String get checkoutApplyPromo => 'Apply';

  @override
  String get checkoutPromoApplied => 'Promo code applied';

  @override
  String get checkoutListPrice => 'Plan price';

  @override
  String get checkoutDiscount => 'Discount';

  @override
  String get checkoutTotal => 'Total';

  @override
  String get checkoutYouPay => 'You pay';

  @override
  String get checkoutCompanyPays => 'Your company pays';

  @override
  String get checkoutConfirm => 'Continue to payment';

  @override
  String get checkoutConfirmFree => 'Activate';

  @override
  String get checkoutNote => 'Your subscription is activated only after the payment provider confirms the payment.';

  @override
  String get checkoutReplacesPending => 'Your earlier unpaid purchase will be cancelled.';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get paymentPending => 'Waiting for payment';

  @override
  String get paymentPendingBody => 'Complete the payment on the payment page. The status updates automatically.';

  @override
  String get paymentAwaitingProvider => 'Waiting for the payment provider to confirm.';

  @override
  String get paymentSucceeded => 'Payment confirmed';

  @override
  String get paymentSucceededBody => 'Your subscription is active. Enjoy your lunches!';

  @override
  String get paymentFailed => 'Payment failed';

  @override
  String get paymentFailedBody => 'You were not charged. You can try again.';

  @override
  String get paymentCancelled => 'Payment cancelled';

  @override
  String get paymentOpenCheckout => 'Open payment page';

  @override
  String get paymentCheckoutFailed => 'The payment page could not be opened.';

  @override
  String get paymentCancel => 'Cancel purchase';

  @override
  String get paymentCancelConfirm => 'Cancel this purchase? No payment will be taken.';

  @override
  String get paymentSandbox => 'Test payment (development only)';

  @override
  String get paymentSandboxApprove => 'Approve payment';

  @override
  String get paymentSandboxDecline => 'Decline';

  @override
  String get paymentToHome => 'Go to home';

  @override
  String get paymentTryAgain => 'Buy again';

  @override
  String get subscriptionStatusACTIVE => 'Active';

  @override
  String get subscriptionStatusPENDING_PAYMENT => 'Awaiting payment';

  @override
  String get subscriptionStatusEXPIRED => 'Expired';

  @override
  String get subscriptionStatusCANCELLED => 'Cancelled';

  @override
  String get subscriptionStatusSUSPENDED => 'Suspended';

  @override
  String get subscriptionHistory => 'Subscription history';

  @override
  String subscriptionPeriod(String from, String to) {
    return '$from – $to';
  }

  @override
  String get subscriptionYouPaid => 'You paid';

  @override
  String get subscriptionCompanyShare => 'Company share';

  @override
  String get subscriptionNone => 'No subscriptions yet';

  @override
  String subscriptionExpiredNotice(String plan) {
    return 'Your \"$plan\" subscription has expired. Choose a plan to continue.';
  }

  @override
  String get historyTitle => 'Lunch history';

  @override
  String get historyEmpty => 'No lunches yet';

  @override
  String get historyDates => 'Date range';

  @override
  String get historyRestaurant => 'Restaurant';

  @override
  String get historyAllRestaurants => 'All restaurants';

  @override
  String get historyCompleted => 'Completed';

  @override
  String get historyCancelled => 'Cancelled';

  @override
  String historyReference(String reference) {
    return 'Ref: $reference';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePersonal => 'Personal information';

  @override
  String get profileAccountType => 'Account type';

  @override
  String get accountTypeB2C => 'Personal';

  @override
  String get accountTypeB2B => 'Corporate';

  @override
  String get profileCompany => 'Company';

  @override
  String get profilePaymentShare => 'Payment split';

  @override
  String get allocationUSER_PAYS_100 => '100% employee';

  @override
  String get allocationSPLIT_50_50 => '50% employee / 50% company';

  @override
  String get allocationCOMPANY_PAYS_100 => '100% company';

  @override
  String get allocationDefault => 'Company default';

  @override
  String get profileJoinCompany => 'Join a company';

  @override
  String get profileJoinCompanyHint => 'Enter the invitation code your company sent to your email.';

  @override
  String get profileJoined => 'You joined the company';

  @override
  String get profileSubscription => 'Subscription';

  @override
  String get profileDevices => 'Devices';

  @override
  String get profileSecurity => 'Security';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get profileLogoutConfirm => 'Sign out of your account?';

  @override
  String get profileEdit => 'Edit';

  @override
  String get profileSaved => 'Saved';

  @override
  String get profileContactChangeNote => 'If you change your email or phone you will need to verify it again.';

  @override
  String get devicesTitle => 'Devices';

  @override
  String get devicesThis => 'This device';

  @override
  String get devicesActive => 'Active';

  @override
  String get devicesRevoked => 'Revoked';

  @override
  String devicesBoundAt(String date) {
    return 'Bound on $date';
  }

  @override
  String get devicesRevoke => 'Remove';

  @override
  String get devicesRevokeConfirm => 'Remove this device? It will be signed out.';

  @override
  String get devicesOnePolicy => 'Your account can be active on one device at a time.';

  @override
  String get securityTitle => 'Security';

  @override
  String get securityChangePassword => 'Change password';

  @override
  String get securityChangePasswordHint => 'We will send a reset code to your email.';

  @override
  String get securityRebind => 'Confirm this device again';

  @override
  String get securityLocationNote =>
      'Your location is checked when you generate a QR code. GPS checks reduce fraud risk but are not absolute protection; suspicious attempts are logged.';

  @override
  String get languageAz => 'Azerbaijani';

  @override
  String get languageEn => 'English';

  @override
  String get languageRu => 'Russian';

  @override
  String get profileVerification => 'Verification';
}
