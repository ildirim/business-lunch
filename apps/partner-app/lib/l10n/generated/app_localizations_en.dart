// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Business Lunch Partner';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonLoadMore => 'Load more';

  @override
  String get commonOpenSettings => 'Open settings';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonAll => 'All';

  @override
  String get commonUnlimited => 'Unlimited';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonNothing => 'Nothing here yet';

  @override
  String get navHome => 'Home';

  @override
  String get navScan => 'Scan';

  @override
  String get navHistory => 'History';

  @override
  String get navStatistics => 'Statistics';

  @override
  String get navMore => 'More';

  @override
  String get loginTitle => 'Partner sign-in';

  @override
  String get loginSubtitle => 'For restaurant staff';

  @override
  String get loginIdentifierLabel => 'Phone or email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginForgot => 'Forgot password?';

  @override
  String get loginDeviceNote => 'Scans are accepted only from the device you sign in on.';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotBody => 'Enter your phone or email. If an account exists, we will send a reset code.';

  @override
  String get forgotSend => 'Send code';

  @override
  String get forgotHaveCode => 'I have a code';

  @override
  String get resetTitle => 'New password';

  @override
  String get resetCodeLabel => 'Reset code';

  @override
  String get resetButton => 'Change password';

  @override
  String get resetDone => 'Password changed. Sign in with your new password.';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationPassword => 'At least 10 characters with letters and digits';

  @override
  String get noticeSessionRevoked => 'Your session was ended. Please sign in again.';

  @override
  String get noticeSessionExpired => 'Your session expired. Please sign in again.';

  @override
  String get noticeAccountInactive => 'Your account is deactivated. Contact your restaurant manager.';

  @override
  String get branchSelectTitle => 'Choose a branch';

  @override
  String get branchSelectBody => 'Scans are checked against the branch you choose. Only branches assigned to you are listed.';

  @override
  String get branchCurrent => 'Current branch';

  @override
  String get branchChange => 'Change branch';

  @override
  String get branchNoneAssigned => 'No branches are assigned to you.';

  @override
  String get branchLunchOn => 'Lunch service is on';

  @override
  String get branchLunchOff => 'Lunch service is paused';

  @override
  String branchLunchHours(String start, String end) {
    return 'Lunch: $start–$end';
  }

  @override
  String get branchOpeningHours => 'Opening hours';

  @override
  String get branchAddress => 'Address';

  @override
  String get branchPhone => 'Phone';

  @override
  String get branchToggleLunch => 'Lunch service';

  @override
  String get branchToggleHint => 'While off, lunch QR codes are not accepted at this branch.';

  @override
  String get branchPauseConfirm => 'Pause lunch service at this branch?';

  @override
  String get branchClosed => 'Closed';

  @override
  String get branchesTitle => 'Branches';

  @override
  String get menusTitle => 'Lunch menus';

  @override
  String get menusEmpty => 'This branch has no menus';

  @override
  String get menuAvailableNow => 'Served now';

  @override
  String get menuNotAvailable => 'Not served now';

  @override
  String get menuReadOnlyNote => 'Menus, prices and plan eligibility are managed by the platform administrators.';

  @override
  String menuServed(String days, String start, String end) {
    return '$days, $start–$end';
  }

  @override
  String get menuStatusDRAFT => 'Draft';

  @override
  String get menuStatusINACTIVE => 'Inactive';

  @override
  String get menuStatusACTIVE => 'Active';

  @override
  String get everyDay => 'Every day';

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
  String get reasonRESTAURANT_INACTIVE => 'Restaurant inactive';

  @override
  String get reasonBRANCH_INACTIVE => 'Branch inactive';

  @override
  String get reasonLUNCH_NOT_OFFERED => 'Lunch service paused';

  @override
  String get reasonMENU_INACTIVE => 'Menu not active';

  @override
  String get reasonMENU_NOT_YET_VALID => 'Menu has not started';

  @override
  String get reasonMENU_EXPIRED => 'Menu has ended';

  @override
  String get reasonNOT_SERVED_TODAY => 'Not served today';

  @override
  String get reasonOUTSIDE_SERVING_HOURS => 'Outside lunch hours';

  @override
  String homeGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String get homeToday => 'Today';

  @override
  String get homeRedemptions => 'Lunches served';

  @override
  String get homeSuccessfulScans => 'Successful scans';

  @override
  String get homeFailedScans => 'Failed scans';

  @override
  String get homePending => 'Awaiting confirmation';

  @override
  String get homePayout => 'Estimated payout';

  @override
  String get homeRecent => 'Recent activity';

  @override
  String get homeScanCta => 'Scan a QR code';

  @override
  String get homeNoActivity => 'No lunches served yet today';

  @override
  String get roleOWNER => 'Owner';

  @override
  String get roleMANAGER => 'Manager';

  @override
  String get roleCASHIER => 'Cashier';

  @override
  String get scanTitle => 'Scan the QR code';

  @override
  String get scanGuidance => 'Place the customer’s QR code inside the frame';

  @override
  String scanBranch(String branch) {
    return 'Branch: $branch';
  }

  @override
  String get scanVerifying => 'Verifying with the server…';

  @override
  String get scanLocating => 'Checking location…';

  @override
  String get scanConfirming => 'Recording the lunch…';

  @override
  String get scanVerifiedTitle => 'QR code verified';

  @override
  String get scanVerifiedHint => 'Make sure you are serving the right meal, then confirm.';

  @override
  String get scanCustomer => 'Customer';

  @override
  String get scanPlan => 'Subscription';

  @override
  String get scanRestaurant => 'Restaurant';

  @override
  String get scanBranchLabel => 'Branch';

  @override
  String get scanMenu => 'Lunch menu';

  @override
  String get scanItems => 'Includes';

  @override
  String get scanRemainingToday => 'Left today';

  @override
  String scanValidFor(int seconds) {
    return '$seconds s left to confirm';
  }

  @override
  String get scanConfirmLunch => 'Confirm lunch';

  @override
  String get scanCancel => 'Cancel';

  @override
  String get scanRedeemedTitle => 'Lunch recorded';

  @override
  String scanReference(String reference) {
    return 'Ref: $reference';
  }

  @override
  String get scanNext => 'Next customer';

  @override
  String get scanFailedTitle => 'Not accepted';

  @override
  String get scanVerificationExpired => 'The confirmation window expired. Scan the code again.';

  @override
  String get scanNotOurCode => 'This is not a Business Lunch QR code.';

  @override
  String get scanCameraDenied => 'Camera access is denied. Allow it in settings to scan.';

  @override
  String get scanCameraUnavailable => 'The camera could not be started.';

  @override
  String get scanTorch => 'Torch';

  @override
  String get scanSwitchCamera => 'Switch camera';

  @override
  String get scanNoBranch => 'Choose a branch before scanning.';

  @override
  String get errQR_EXPIRED => 'The QR code has expired. Ask the customer to generate a new one.';

  @override
  String get errQR_ALREADY_USED => 'This QR code has already been used.';

  @override
  String get errQR_ALREADY_SCANNED => 'This QR code is already being redeemed by another staff member.';

  @override
  String get errQR_INVALID => 'Invalid QR code.';

  @override
  String get errQR_REVOKED => 'This code was replaced. Ask the customer to show the new one.';

  @override
  String get errQR_FAILED => 'This QR code can no longer be used.';

  @override
  String get errQR_BRANCH_MISMATCH => 'This code was generated for another branch.';

  @override
  String get errSUBSCRIPTION_NOT_ACTIVE => 'The customer’s subscription is not active or has expired.';

  @override
  String get errMENU_NOT_IN_PLAN => 'This menu is not included in the customer’s plan.';

  @override
  String get errBRANCH_NOT_AUTHORIZED => 'You are not authorized to redeem lunches at this branch.';

  @override
  String get errSCANNER_DEVICE_NOT_AUTHORIZED => 'Scans must come from the device you signed in on. Sign in again.';

  @override
  String get errSTAFF_ACCESS_DISABLED => 'Staff access is disabled.';

  @override
  String errLOCATION_OUT_OF_RANGE(String distance) {
    return 'This device is too far from the branch ($distance).';
  }

  @override
  String get errLOCATION_MOCKED => 'A simulated location was detected.';

  @override
  String get errLOCATION_ACCURACY => 'Location accuracy is too low. Try again.';

  @override
  String get errLOCATION_STALE => 'Location is out of date. Try again.';

  @override
  String get errLOCATION_REJECTED => 'Location could not be verified. Check the device clock and GPS.';

  @override
  String get errDAILY_LIMIT_REACHED => 'The customer has used today’s lunch.';

  @override
  String get errMONTHLY_LIMIT_REACHED => 'The customer has reached the monthly lunch limit.';

  @override
  String get errTOTAL_LIMIT_REACHED => 'The customer has used all lunches of the subscription.';

  @override
  String get errLUNCH_NOT_AVAILABLE => 'This lunch is not available right now.';

  @override
  String get errCUSTOMER_INACTIVE => 'The customer’s account is not active.';

  @override
  String get errINVALID_VERIFICATION => 'This confirmation is not valid for your session. Scan again.';

  @override
  String get errREDEMPTION_IN_PROGRESS => 'Still processing. Wait a moment.';

  @override
  String get errINVALID_CREDENTIALS => 'Wrong phone/email or password.';

  @override
  String get errINVALID_RESET_TOKEN => 'The reset code is invalid or expired.';

  @override
  String get errMISSING_PERMISSION => 'You do not have permission for this.';

  @override
  String get errNoInternet => 'No internet connection. Check your connection.';

  @override
  String get errTimeout => 'The server is not responding. Try again.';

  @override
  String get errServer => 'Something went wrong on our side. Try again shortly.';

  @override
  String get errUnauthorized => 'Please sign in again.';

  @override
  String get errForbidden => 'You are not allowed to do this.';

  @override
  String get errNotFound => 'Not found.';

  @override
  String get errConflict => 'This was already done.';

  @override
  String get errValidation => 'Please check the information.';

  @override
  String get errTooManyRequests => 'Too many attempts. Wait a minute.';

  @override
  String get errUnknown => 'Something unexpected happened.';

  @override
  String get locationDisabled => 'Location services are off. Turn on GPS.';

  @override
  String get locationDenied => 'Location permission was denied. We need to confirm you are at the branch.';

  @override
  String get locationDeniedForever => 'Location permission is blocked. Allow it in the app settings.';

  @override
  String get locationUnavailable => 'Location could not be determined. Try again.';

  @override
  String get locationAccuracy => 'Location is not precise enough. Wait a moment.';

  @override
  String distanceMeters(String meters) {
    return '$meters m';
  }

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get historyTitle => 'Transaction history';

  @override
  String get historyEmpty => 'No lunches in this period';

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String get historyLast7 => 'Last 7 days';

  @override
  String get historyLast30 => 'Last 30 days';

  @override
  String get historyCustom => 'Custom';

  @override
  String get historyMenu => 'Menu';

  @override
  String get historyAllMenus => 'All menus';

  @override
  String get historyStatus => 'Status';

  @override
  String get historyCompleted => 'Completed';

  @override
  String get historyCancelled => 'Cancelled';

  @override
  String historyStaff(String name) {
    return 'Staff: $name';
  }

  @override
  String historyPayout(String amount) {
    return 'Payout: $amount';
  }

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsToday => 'Today';

  @override
  String get statsWeek => 'Last 7 days';

  @override
  String get statsMonth => 'This month';

  @override
  String get statsRedemptions => 'Lunches';

  @override
  String get statsPayout => 'Estimated payout';

  @override
  String get statsFailed => 'Failed verifications';

  @override
  String get statsDaily => 'Daily lunches (30 days)';

  @override
  String get statsTopMenus => 'Most popular menus (this month)';

  @override
  String get statsFailureReasons => 'Failure reasons (30 days)';

  @override
  String get statsNoData => 'No data';

  @override
  String get statsRestricted => 'Statistics are available to owners and managers.';

  @override
  String get staffTitle => 'Staff';

  @override
  String get staffEmpty => 'No staff found';

  @override
  String get staffBranches => 'Branches';

  @override
  String staffLastLogin(String date) {
    return 'Last sign-in: $date';
  }

  @override
  String get staffNeverLoggedIn => 'Never signed in';

  @override
  String get staffStatusACTIVE => 'Active';

  @override
  String get staffStatusSUSPENDED => 'Suspended';

  @override
  String get staffStatusDISABLED => 'Disabled';

  @override
  String get staffReadOnlyNote => 'Staff accounts are created and changed by the platform administrators.';

  @override
  String get staffSearch => 'Name or phone';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmpty => 'No notifications';

  @override
  String get moreTitle => 'More';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileRole => 'Role';

  @override
  String get profileRestaurant => 'Restaurant';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLogout => 'Sign out';

  @override
  String get profileLogoutConfirm => 'Sign out?';

  @override
  String get languageAz => 'Azerbaijani';

  @override
  String get languageEn => 'English';

  @override
  String get languageRu => 'Russian';
}
