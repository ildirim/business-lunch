import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_az.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('az'), Locale('en'), Locale('ru')];

  /// No description provided for @appName.
  ///
  /// In az, this message translates to:
  /// **'Business Lunch Partner'**
  String get appName;

  /// No description provided for @commonRetry.
  ///
  /// In az, this message translates to:
  /// **'Yenidən cəhd et'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In az, this message translates to:
  /// **'Ləğv et'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In az, this message translates to:
  /// **'Təsdiqlə'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In az, this message translates to:
  /// **'Bağla'**
  String get commonClose;

  /// No description provided for @commonApply.
  ///
  /// In az, this message translates to:
  /// **'Tətbiq et'**
  String get commonApply;

  /// No description provided for @commonLoadMore.
  ///
  /// In az, this message translates to:
  /// **'Daha çox'**
  String get commonLoadMore;

  /// No description provided for @commonOpenSettings.
  ///
  /// In az, this message translates to:
  /// **'Ayarları aç'**
  String get commonOpenSettings;

  /// No description provided for @commonRefresh.
  ///
  /// In az, this message translates to:
  /// **'Yenilə'**
  String get commonRefresh;

  /// No description provided for @commonAll.
  ///
  /// In az, this message translates to:
  /// **'Hamısı'**
  String get commonAll;

  /// No description provided for @commonUnlimited.
  ///
  /// In az, this message translates to:
  /// **'Limitsiz'**
  String get commonUnlimited;

  /// No description provided for @commonSeeAll.
  ///
  /// In az, this message translates to:
  /// **'Hamısı'**
  String get commonSeeAll;

  /// No description provided for @commonNothing.
  ///
  /// In az, this message translates to:
  /// **'Hələ heç nə yoxdur'**
  String get commonNothing;

  /// No description provided for @navHome.
  ///
  /// In az, this message translates to:
  /// **'Əsas'**
  String get navHome;

  /// No description provided for @navScan.
  ///
  /// In az, this message translates to:
  /// **'Skan'**
  String get navScan;

  /// No description provided for @navHistory.
  ///
  /// In az, this message translates to:
  /// **'Tarixçə'**
  String get navHistory;

  /// No description provided for @navStatistics.
  ///
  /// In az, this message translates to:
  /// **'Statistika'**
  String get navStatistics;

  /// No description provided for @navMore.
  ///
  /// In az, this message translates to:
  /// **'Digər'**
  String get navMore;

  /// No description provided for @loginTitle.
  ///
  /// In az, this message translates to:
  /// **'Tərəfdaş girişi'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In az, this message translates to:
  /// **'Restoran əməkdaşları üçün'**
  String get loginSubtitle;

  /// No description provided for @loginIdentifierLabel.
  ///
  /// In az, this message translates to:
  /// **'Telefon və ya e-poçt'**
  String get loginIdentifierLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In az, this message translates to:
  /// **'Şifrə'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In az, this message translates to:
  /// **'Daxil ol'**
  String get loginButton;

  /// No description provided for @loginForgot.
  ///
  /// In az, this message translates to:
  /// **'Şifrəni unutmusunuz?'**
  String get loginForgot;

  /// No description provided for @loginDeviceNote.
  ///
  /// In az, this message translates to:
  /// **'Skanlar yalnız daxil olduğunuz cihazdan qəbul edilir.'**
  String get loginDeviceNote;

  /// No description provided for @forgotTitle.
  ///
  /// In az, this message translates to:
  /// **'Şifrənin bərpası'**
  String get forgotTitle;

  /// No description provided for @forgotBody.
  ///
  /// In az, this message translates to:
  /// **'Telefon və ya e-poçtunuzu daxil edin. Hesab mövcuddursa, bərpa kodu göndəriləcək.'**
  String get forgotBody;

  /// No description provided for @forgotSend.
  ///
  /// In az, this message translates to:
  /// **'Kodu göndər'**
  String get forgotSend;

  /// No description provided for @forgotHaveCode.
  ///
  /// In az, this message translates to:
  /// **'Kodum var'**
  String get forgotHaveCode;

  /// No description provided for @resetTitle.
  ///
  /// In az, this message translates to:
  /// **'Yeni şifrə'**
  String get resetTitle;

  /// No description provided for @resetCodeLabel.
  ///
  /// In az, this message translates to:
  /// **'Bərpa kodu'**
  String get resetCodeLabel;

  /// No description provided for @resetButton.
  ///
  /// In az, this message translates to:
  /// **'Şifrəni dəyiş'**
  String get resetButton;

  /// No description provided for @resetDone.
  ///
  /// In az, this message translates to:
  /// **'Şifrə dəyişdirildi. Yeni şifrə ilə daxil olun.'**
  String get resetDone;

  /// No description provided for @validationRequired.
  ///
  /// In az, this message translates to:
  /// **'Bu sahə məcburidir'**
  String get validationRequired;

  /// No description provided for @validationPassword.
  ///
  /// In az, this message translates to:
  /// **'Ən azı 10 simvol, hərf və rəqəm olmalıdır'**
  String get validationPassword;

  /// No description provided for @noticeSessionRevoked.
  ///
  /// In az, this message translates to:
  /// **'Sessiyanız bağlandı. Yenidən daxil olun.'**
  String get noticeSessionRevoked;

  /// No description provided for @noticeSessionExpired.
  ///
  /// In az, this message translates to:
  /// **'Sessiyanın müddəti bitdi. Yenidən daxil olun.'**
  String get noticeSessionExpired;

  /// No description provided for @noticeAccountInactive.
  ///
  /// In az, this message translates to:
  /// **'Hesabınız deaktiv edilib. Restoran rəhbərliyi ilə əlaqə saxlayın.'**
  String get noticeAccountInactive;

  /// No description provided for @branchSelectTitle.
  ///
  /// In az, this message translates to:
  /// **'Filial seçin'**
  String get branchSelectTitle;

  /// No description provided for @branchSelectBody.
  ///
  /// In az, this message translates to:
  /// **'Skanlar seçdiyiniz filial üçün yoxlanılır. Yalnız sizə təyin olunmuş filiallar göstərilir.'**
  String get branchSelectBody;

  /// No description provided for @branchCurrent.
  ///
  /// In az, this message translates to:
  /// **'Cari filial'**
  String get branchCurrent;

  /// No description provided for @branchChange.
  ///
  /// In az, this message translates to:
  /// **'Filialı dəyiş'**
  String get branchChange;

  /// No description provided for @branchNoneAssigned.
  ///
  /// In az, this message translates to:
  /// **'Sizə heç bir filial təyin olunmayıb.'**
  String get branchNoneAssigned;

  /// No description provided for @branchLunchOn.
  ///
  /// In az, this message translates to:
  /// **'Nahar xidməti aktivdir'**
  String get branchLunchOn;

  /// No description provided for @branchLunchOff.
  ///
  /// In az, this message translates to:
  /// **'Nahar xidməti dayandırılıb'**
  String get branchLunchOff;

  /// No description provided for @branchLunchHours.
  ///
  /// In az, this message translates to:
  /// **'Nahar: {start}–{end}'**
  String branchLunchHours(String start, String end);

  /// No description provided for @branchOpeningHours.
  ///
  /// In az, this message translates to:
  /// **'İş saatları'**
  String get branchOpeningHours;

  /// No description provided for @branchAddress.
  ///
  /// In az, this message translates to:
  /// **'Ünvan'**
  String get branchAddress;

  /// No description provided for @branchPhone.
  ///
  /// In az, this message translates to:
  /// **'Telefon'**
  String get branchPhone;

  /// No description provided for @branchToggleLunch.
  ///
  /// In az, this message translates to:
  /// **'Nahar xidməti'**
  String get branchToggleLunch;

  /// No description provided for @branchToggleHint.
  ///
  /// In az, this message translates to:
  /// **'Söndürüldükdə bu filialda QR kodlar qəbul edilmir.'**
  String get branchToggleHint;

  /// No description provided for @branchPauseConfirm.
  ///
  /// In az, this message translates to:
  /// **'Bu filialda nahar xidməti dayandırılsın?'**
  String get branchPauseConfirm;

  /// No description provided for @branchClosed.
  ///
  /// In az, this message translates to:
  /// **'Bağlı'**
  String get branchClosed;

  /// No description provided for @branchesTitle.
  ///
  /// In az, this message translates to:
  /// **'Filiallar'**
  String get branchesTitle;

  /// No description provided for @menusTitle.
  ///
  /// In az, this message translates to:
  /// **'Nahar menyuları'**
  String get menusTitle;

  /// No description provided for @menusEmpty.
  ///
  /// In az, this message translates to:
  /// **'Bu filialda menyu yoxdur'**
  String get menusEmpty;

  /// No description provided for @menuAvailableNow.
  ///
  /// In az, this message translates to:
  /// **'İndi verilir'**
  String get menuAvailableNow;

  /// No description provided for @menuNotAvailable.
  ///
  /// In az, this message translates to:
  /// **'İndi verilmir'**
  String get menuNotAvailable;

  /// No description provided for @menuReadOnlyNote.
  ///
  /// In az, this message translates to:
  /// **'Menyu, qiymət və plan uyğunluğu platforma administratoru tərəfindən idarə olunur.'**
  String get menuReadOnlyNote;

  /// No description provided for @menuServed.
  ///
  /// In az, this message translates to:
  /// **'{days}, {start}–{end}'**
  String menuServed(String days, String start, String end);

  /// No description provided for @menuStatusDRAFT.
  ///
  /// In az, this message translates to:
  /// **'Qaralama'**
  String get menuStatusDRAFT;

  /// No description provided for @menuStatusINACTIVE.
  ///
  /// In az, this message translates to:
  /// **'Deaktiv'**
  String get menuStatusINACTIVE;

  /// No description provided for @menuStatusACTIVE.
  ///
  /// In az, this message translates to:
  /// **'Aktiv'**
  String get menuStatusACTIVE;

  /// No description provided for @everyDay.
  ///
  /// In az, this message translates to:
  /// **'Hər gün'**
  String get everyDay;

  /// No description provided for @weekdayShort1.
  ///
  /// In az, this message translates to:
  /// **'B.e'**
  String get weekdayShort1;

  /// No description provided for @weekdayShort2.
  ///
  /// In az, this message translates to:
  /// **'Ç.a'**
  String get weekdayShort2;

  /// No description provided for @weekdayShort3.
  ///
  /// In az, this message translates to:
  /// **'Ç'**
  String get weekdayShort3;

  /// No description provided for @weekdayShort4.
  ///
  /// In az, this message translates to:
  /// **'C.a'**
  String get weekdayShort4;

  /// No description provided for @weekdayShort5.
  ///
  /// In az, this message translates to:
  /// **'C'**
  String get weekdayShort5;

  /// No description provided for @weekdayShort6.
  ///
  /// In az, this message translates to:
  /// **'Ş'**
  String get weekdayShort6;

  /// No description provided for @weekdayShort7.
  ///
  /// In az, this message translates to:
  /// **'B'**
  String get weekdayShort7;

  /// No description provided for @reasonRESTAURANT_INACTIVE.
  ///
  /// In az, this message translates to:
  /// **'Restoran deaktivdir'**
  String get reasonRESTAURANT_INACTIVE;

  /// No description provided for @reasonBRANCH_INACTIVE.
  ///
  /// In az, this message translates to:
  /// **'Filial deaktivdir'**
  String get reasonBRANCH_INACTIVE;

  /// No description provided for @reasonLUNCH_NOT_OFFERED.
  ///
  /// In az, this message translates to:
  /// **'Nahar xidməti dayandırılıb'**
  String get reasonLUNCH_NOT_OFFERED;

  /// No description provided for @reasonMENU_INACTIVE.
  ///
  /// In az, this message translates to:
  /// **'Menyu aktiv deyil'**
  String get reasonMENU_INACTIVE;

  /// No description provided for @reasonMENU_NOT_YET_VALID.
  ///
  /// In az, this message translates to:
  /// **'Menyu hələ başlamayıb'**
  String get reasonMENU_NOT_YET_VALID;

  /// No description provided for @reasonMENU_EXPIRED.
  ///
  /// In az, this message translates to:
  /// **'Menyunun müddəti bitib'**
  String get reasonMENU_EXPIRED;

  /// No description provided for @reasonNOT_SERVED_TODAY.
  ///
  /// In az, this message translates to:
  /// **'Bu gün verilmir'**
  String get reasonNOT_SERVED_TODAY;

  /// No description provided for @reasonOUTSIDE_SERVING_HOURS.
  ///
  /// In az, this message translates to:
  /// **'Nahar saatlarından kənar'**
  String get reasonOUTSIDE_SERVING_HOURS;

  /// No description provided for @homeGreeting.
  ///
  /// In az, this message translates to:
  /// **'Salam, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeToday.
  ///
  /// In az, this message translates to:
  /// **'Bu gün'**
  String get homeToday;

  /// No description provided for @homeRedemptions.
  ///
  /// In az, this message translates to:
  /// **'Naharlar'**
  String get homeRedemptions;

  /// No description provided for @homeSuccessfulScans.
  ///
  /// In az, this message translates to:
  /// **'Uğurlu skan'**
  String get homeSuccessfulScans;

  /// No description provided for @homeFailedScans.
  ///
  /// In az, this message translates to:
  /// **'Uğursuz skan'**
  String get homeFailedScans;

  /// No description provided for @homePending.
  ///
  /// In az, this message translates to:
  /// **'Təsdiq gözləyir'**
  String get homePending;

  /// No description provided for @homePayout.
  ///
  /// In az, this message translates to:
  /// **'Təxmini ödəniş'**
  String get homePayout;

  /// No description provided for @homeRecent.
  ///
  /// In az, this message translates to:
  /// **'Son əməliyyatlar'**
  String get homeRecent;

  /// No description provided for @homeScanCta.
  ///
  /// In az, this message translates to:
  /// **'QR kodu skan et'**
  String get homeScanCta;

  /// No description provided for @homeNoActivity.
  ///
  /// In az, this message translates to:
  /// **'Bu gün hələ nahar verilməyib'**
  String get homeNoActivity;

  /// No description provided for @roleOWNER.
  ///
  /// In az, this message translates to:
  /// **'Sahibkar'**
  String get roleOWNER;

  /// No description provided for @roleMANAGER.
  ///
  /// In az, this message translates to:
  /// **'Menecer'**
  String get roleMANAGER;

  /// No description provided for @roleCASHIER.
  ///
  /// In az, this message translates to:
  /// **'Kassir'**
  String get roleCASHIER;

  /// No description provided for @scanTitle.
  ///
  /// In az, this message translates to:
  /// **'QR kodu skan edin'**
  String get scanTitle;

  /// No description provided for @scanGuidance.
  ///
  /// In az, this message translates to:
  /// **'Müştərinin QR kodunu çərçivəyə yerləşdirin'**
  String get scanGuidance;

  /// No description provided for @scanBranch.
  ///
  /// In az, this message translates to:
  /// **'Filial: {branch}'**
  String scanBranch(String branch);

  /// No description provided for @scanVerifying.
  ///
  /// In az, this message translates to:
  /// **'Server yoxlayır…'**
  String get scanVerifying;

  /// No description provided for @scanLocating.
  ///
  /// In az, this message translates to:
  /// **'Məkan yoxlanılır…'**
  String get scanLocating;

  /// No description provided for @scanConfirming.
  ///
  /// In az, this message translates to:
  /// **'Nahar qeydə alınır…'**
  String get scanConfirming;

  /// No description provided for @scanVerifiedTitle.
  ///
  /// In az, this message translates to:
  /// **'QR kod təsdiqləndi'**
  String get scanVerifiedTitle;

  /// No description provided for @scanVerifiedHint.
  ///
  /// In az, this message translates to:
  /// **'Düzgün yeməyi verdiyinizə əmin olun, sonra təsdiqləyin.'**
  String get scanVerifiedHint;

  /// No description provided for @scanCustomer.
  ///
  /// In az, this message translates to:
  /// **'Müştəri'**
  String get scanCustomer;

  /// No description provided for @scanPlan.
  ///
  /// In az, this message translates to:
  /// **'Abunəlik'**
  String get scanPlan;

  /// No description provided for @scanRestaurant.
  ///
  /// In az, this message translates to:
  /// **'Restoran'**
  String get scanRestaurant;

  /// No description provided for @scanBranchLabel.
  ///
  /// In az, this message translates to:
  /// **'Filial'**
  String get scanBranchLabel;

  /// No description provided for @scanMenu.
  ///
  /// In az, this message translates to:
  /// **'Nahar menyusu'**
  String get scanMenu;

  /// No description provided for @scanItems.
  ///
  /// In az, this message translates to:
  /// **'Tərkibi'**
  String get scanItems;

  /// No description provided for @scanRemainingToday.
  ///
  /// In az, this message translates to:
  /// **'Bu gün qalan'**
  String get scanRemainingToday;

  /// No description provided for @scanValidFor.
  ///
  /// In az, this message translates to:
  /// **'Təsdiq üçün {seconds} san.'**
  String scanValidFor(int seconds);

  /// No description provided for @scanConfirmLunch.
  ///
  /// In az, this message translates to:
  /// **'Naharı təsdiqlə'**
  String get scanConfirmLunch;

  /// No description provided for @scanCancel.
  ///
  /// In az, this message translates to:
  /// **'Ləğv et'**
  String get scanCancel;

  /// No description provided for @scanRedeemedTitle.
  ///
  /// In az, this message translates to:
  /// **'Nahar qeydə alındı'**
  String get scanRedeemedTitle;

  /// No description provided for @scanReference.
  ///
  /// In az, this message translates to:
  /// **'Ref: {reference}'**
  String scanReference(String reference);

  /// No description provided for @scanNext.
  ///
  /// In az, this message translates to:
  /// **'Növbəti müştəri'**
  String get scanNext;

  /// No description provided for @scanFailedTitle.
  ///
  /// In az, this message translates to:
  /// **'Qəbul edilmədi'**
  String get scanFailedTitle;

  /// No description provided for @scanVerificationExpired.
  ///
  /// In az, this message translates to:
  /// **'Təsdiq müddəti bitdi. Kodu yenidən skan edin.'**
  String get scanVerificationExpired;

  /// No description provided for @scanNotOurCode.
  ///
  /// In az, this message translates to:
  /// **'Bu Business Lunch QR kodu deyil.'**
  String get scanNotOurCode;

  /// No description provided for @scanCameraDenied.
  ///
  /// In az, this message translates to:
  /// **'Kameraya icazə verilməyib. Skan üçün ayarlardan icazə verin.'**
  String get scanCameraDenied;

  /// No description provided for @scanCameraUnavailable.
  ///
  /// In az, this message translates to:
  /// **'Kamera işə salına bilmədi.'**
  String get scanCameraUnavailable;

  /// No description provided for @scanTorch.
  ///
  /// In az, this message translates to:
  /// **'Fənər'**
  String get scanTorch;

  /// No description provided for @scanSwitchCamera.
  ///
  /// In az, this message translates to:
  /// **'Kameranı dəyiş'**
  String get scanSwitchCamera;

  /// No description provided for @scanNoBranch.
  ///
  /// In az, this message translates to:
  /// **'Skan etmək üçün əvvəlcə filial seçin.'**
  String get scanNoBranch;

  /// No description provided for @errQR_EXPIRED.
  ///
  /// In az, this message translates to:
  /// **'QR kodun müddəti bitib. Müştəridən yeni kod yaratmasını xahiş edin.'**
  String get errQR_EXPIRED;

  /// No description provided for @errQR_ALREADY_USED.
  ///
  /// In az, this message translates to:
  /// **'Bu QR kod artıq istifadə olunub.'**
  String get errQR_ALREADY_USED;

  /// No description provided for @errQR_ALREADY_SCANNED.
  ///
  /// In az, this message translates to:
  /// **'Bu QR kod artıq başqa əməkdaş tərəfindən skan edilib.'**
  String get errQR_ALREADY_SCANNED;

  /// No description provided for @errQR_INVALID.
  ///
  /// In az, this message translates to:
  /// **'Etibarsız QR kod.'**
  String get errQR_INVALID;

  /// No description provided for @errQR_REVOKED.
  ///
  /// In az, this message translates to:
  /// **'Bu kod əvəz olunub. Müştəridən yeni kodu göstərməsini xahiş edin.'**
  String get errQR_REVOKED;

  /// No description provided for @errQR_FAILED.
  ///
  /// In az, this message translates to:
  /// **'Bu QR kod artıq istifadə edilə bilməz.'**
  String get errQR_FAILED;

  /// No description provided for @errQR_BRANCH_MISMATCH.
  ///
  /// In az, this message translates to:
  /// **'Bu kod başqa filial üçün yaradılıb.'**
  String get errQR_BRANCH_MISMATCH;

  /// No description provided for @errSUBSCRIPTION_NOT_ACTIVE.
  ///
  /// In az, this message translates to:
  /// **'Müştərinin abunəliyi aktiv deyil və ya müddəti bitib.'**
  String get errSUBSCRIPTION_NOT_ACTIVE;

  /// No description provided for @errMENU_NOT_IN_PLAN.
  ///
  /// In az, this message translates to:
  /// **'Bu menyu müştərinin planına daxil deyil.'**
  String get errMENU_NOT_IN_PLAN;

  /// No description provided for @errBRANCH_NOT_AUTHORIZED.
  ///
  /// In az, this message translates to:
  /// **'Bu filialda nahar qeydə almağa icazəniz yoxdur.'**
  String get errBRANCH_NOT_AUTHORIZED;

  /// No description provided for @errSCANNER_DEVICE_NOT_AUTHORIZED.
  ///
  /// In az, this message translates to:
  /// **'Skan yalnız daxil olduğunuz cihazdan edilə bilər. Yenidən daxil olun.'**
  String get errSCANNER_DEVICE_NOT_AUTHORIZED;

  /// No description provided for @errSTAFF_ACCESS_DISABLED.
  ///
  /// In az, this message translates to:
  /// **'Əməkdaş girişi deaktiv edilib.'**
  String get errSTAFF_ACCESS_DISABLED;

  /// No description provided for @errLOCATION_OUT_OF_RANGE.
  ///
  /// In az, this message translates to:
  /// **'Bu cihaz filialdan çox uzaqdadır ({distance}).'**
  String errLOCATION_OUT_OF_RANGE(String distance);

  /// No description provided for @errLOCATION_MOCKED.
  ///
  /// In az, this message translates to:
  /// **'Saxta məkan aşkarlandı.'**
  String get errLOCATION_MOCKED;

  /// No description provided for @errLOCATION_ACCURACY.
  ///
  /// In az, this message translates to:
  /// **'Məkan dəqiqliyi kifayət deyil. Yenidən cəhd edin.'**
  String get errLOCATION_ACCURACY;

  /// No description provided for @errLOCATION_STALE.
  ///
  /// In az, this message translates to:
  /// **'Məkan məlumatı köhnədir. Yenidən cəhd edin.'**
  String get errLOCATION_STALE;

  /// No description provided for @errLOCATION_REJECTED.
  ///
  /// In az, this message translates to:
  /// **'Məkan təsdiqlənmədi. Cihazın saatını və GPS-i yoxlayın.'**
  String get errLOCATION_REJECTED;

  /// No description provided for @errDAILY_LIMIT_REACHED.
  ///
  /// In az, this message translates to:
  /// **'Müştərinin bu günkü nahar limiti bitib.'**
  String get errDAILY_LIMIT_REACHED;

  /// No description provided for @errMONTHLY_LIMIT_REACHED.
  ///
  /// In az, this message translates to:
  /// **'Müştərinin aylıq nahar limiti bitib.'**
  String get errMONTHLY_LIMIT_REACHED;

  /// No description provided for @errTOTAL_LIMIT_REACHED.
  ///
  /// In az, this message translates to:
  /// **'Müştərinin abunəliyindəki bütün naharlar istifadə olunub.'**
  String get errTOTAL_LIMIT_REACHED;

  /// No description provided for @errLUNCH_NOT_AVAILABLE.
  ///
  /// In az, this message translates to:
  /// **'Bu nahar hazırda mövcud deyil.'**
  String get errLUNCH_NOT_AVAILABLE;

  /// No description provided for @errCUSTOMER_INACTIVE.
  ///
  /// In az, this message translates to:
  /// **'Müştərinin hesabı aktiv deyil.'**
  String get errCUSTOMER_INACTIVE;

  /// No description provided for @errINVALID_VERIFICATION.
  ///
  /// In az, this message translates to:
  /// **'Bu təsdiq sizin sessiyanız üçün etibarlı deyil. Kodu yenidən skan edin.'**
  String get errINVALID_VERIFICATION;

  /// No description provided for @errREDEMPTION_IN_PROGRESS.
  ///
  /// In az, this message translates to:
  /// **'Əməliyyat hələ icra olunur. Bir an gözləyin.'**
  String get errREDEMPTION_IN_PROGRESS;

  /// No description provided for @errINVALID_CREDENTIALS.
  ///
  /// In az, this message translates to:
  /// **'Telefon/e-poçt və ya şifrə yanlışdır.'**
  String get errINVALID_CREDENTIALS;

  /// No description provided for @errINVALID_RESET_TOKEN.
  ///
  /// In az, this message translates to:
  /// **'Bərpa kodu yanlışdır və ya müddəti bitib.'**
  String get errINVALID_RESET_TOKEN;

  /// No description provided for @errMISSING_PERMISSION.
  ///
  /// In az, this message translates to:
  /// **'Bu əməliyyata icazəniz yoxdur.'**
  String get errMISSING_PERMISSION;

  /// No description provided for @errNoInternet.
  ///
  /// In az, this message translates to:
  /// **'İnternet bağlantısı yoxdur. Bağlantını yoxlayın.'**
  String get errNoInternet;

  /// No description provided for @errTimeout.
  ///
  /// In az, this message translates to:
  /// **'Server cavab vermir. Yenidən cəhd edin.'**
  String get errTimeout;

  /// No description provided for @errServer.
  ///
  /// In az, this message translates to:
  /// **'Serverdə xəta baş verdi. Bir az sonra yenidən cəhd edin.'**
  String get errServer;

  /// No description provided for @errUnauthorized.
  ///
  /// In az, this message translates to:
  /// **'Yenidən daxil olmalısınız.'**
  String get errUnauthorized;

  /// No description provided for @errForbidden.
  ///
  /// In az, this message translates to:
  /// **'Bu əməliyyata icazəniz yoxdur.'**
  String get errForbidden;

  /// No description provided for @errNotFound.
  ///
  /// In az, this message translates to:
  /// **'Məlumat tapılmadı.'**
  String get errNotFound;

  /// No description provided for @errConflict.
  ///
  /// In az, this message translates to:
  /// **'Əməliyyat artıq icra olunub.'**
  String get errConflict;

  /// No description provided for @errValidation.
  ///
  /// In az, this message translates to:
  /// **'Məlumatları yoxlayın.'**
  String get errValidation;

  /// No description provided for @errTooManyRequests.
  ///
  /// In az, this message translates to:
  /// **'Çox sayda cəhd. Bir dəqiqə gözləyin.'**
  String get errTooManyRequests;

  /// No description provided for @errUnknown.
  ///
  /// In az, this message translates to:
  /// **'Gözlənilməz xəta baş verdi.'**
  String get errUnknown;

  /// No description provided for @locationDisabled.
  ///
  /// In az, this message translates to:
  /// **'GPS söndürülüb. Məkan xidmətlərini aktiv edin.'**
  String get locationDisabled;

  /// No description provided for @locationDenied.
  ///
  /// In az, this message translates to:
  /// **'Məkana icazə verilməyib. Skan üçün filialda olduğunuzu təsdiqləməliyik.'**
  String get locationDenied;

  /// No description provided for @locationDeniedForever.
  ///
  /// In az, this message translates to:
  /// **'Məkan icazəsi bağlıdır. Tətbiq ayarlarından icazə verin.'**
  String get locationDeniedForever;

  /// No description provided for @locationUnavailable.
  ///
  /// In az, this message translates to:
  /// **'Məkan müəyyən edilə bilmədi. Yenidən cəhd edin.'**
  String get locationUnavailable;

  /// No description provided for @locationAccuracy.
  ///
  /// In az, this message translates to:
  /// **'Məkan dəqiqliyi kifayət deyil. Bir az gözləyin.'**
  String get locationAccuracy;

  /// No description provided for @distanceMeters.
  ///
  /// In az, this message translates to:
  /// **'{meters} m'**
  String distanceMeters(String meters);

  /// No description provided for @distanceKm.
  ///
  /// In az, this message translates to:
  /// **'{km} km'**
  String distanceKm(String km);

  /// No description provided for @historyTitle.
  ///
  /// In az, this message translates to:
  /// **'Əməliyyat tarixçəsi'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In az, this message translates to:
  /// **'Seçilmiş dövrdə nahar yoxdur'**
  String get historyEmpty;

  /// No description provided for @historyToday.
  ///
  /// In az, this message translates to:
  /// **'Bu gün'**
  String get historyToday;

  /// No description provided for @historyYesterday.
  ///
  /// In az, this message translates to:
  /// **'Dünən'**
  String get historyYesterday;

  /// No description provided for @historyLast7.
  ///
  /// In az, this message translates to:
  /// **'Son 7 gün'**
  String get historyLast7;

  /// No description provided for @historyLast30.
  ///
  /// In az, this message translates to:
  /// **'Son 30 gün'**
  String get historyLast30;

  /// No description provided for @historyCustom.
  ///
  /// In az, this message translates to:
  /// **'Tarix seç'**
  String get historyCustom;

  /// No description provided for @historyMenu.
  ///
  /// In az, this message translates to:
  /// **'Menyu'**
  String get historyMenu;

  /// No description provided for @historyAllMenus.
  ///
  /// In az, this message translates to:
  /// **'Bütün menyular'**
  String get historyAllMenus;

  /// No description provided for @historyStatus.
  ///
  /// In az, this message translates to:
  /// **'Status'**
  String get historyStatus;

  /// No description provided for @historyCompleted.
  ///
  /// In az, this message translates to:
  /// **'Tamamlandı'**
  String get historyCompleted;

  /// No description provided for @historyCancelled.
  ///
  /// In az, this message translates to:
  /// **'Ləğv edildi'**
  String get historyCancelled;

  /// No description provided for @historyStaff.
  ///
  /// In az, this message translates to:
  /// **'Əməkdaş: {name}'**
  String historyStaff(String name);

  /// No description provided for @historyPayout.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş: {amount}'**
  String historyPayout(String amount);

  /// No description provided for @statsTitle.
  ///
  /// In az, this message translates to:
  /// **'Statistika'**
  String get statsTitle;

  /// No description provided for @statsToday.
  ///
  /// In az, this message translates to:
  /// **'Bu gün'**
  String get statsToday;

  /// No description provided for @statsWeek.
  ///
  /// In az, this message translates to:
  /// **'Son 7 gün'**
  String get statsWeek;

  /// No description provided for @statsMonth.
  ///
  /// In az, this message translates to:
  /// **'Bu ay'**
  String get statsMonth;

  /// No description provided for @statsRedemptions.
  ///
  /// In az, this message translates to:
  /// **'Naharlar'**
  String get statsRedemptions;

  /// No description provided for @statsPayout.
  ///
  /// In az, this message translates to:
  /// **'Təxmini ödəniş'**
  String get statsPayout;

  /// No description provided for @statsFailed.
  ///
  /// In az, this message translates to:
  /// **'Uğursuz yoxlamalar'**
  String get statsFailed;

  /// No description provided for @statsDaily.
  ///
  /// In az, this message translates to:
  /// **'Gündəlik naharlar (30 gün)'**
  String get statsDaily;

  /// No description provided for @statsTopMenus.
  ///
  /// In az, this message translates to:
  /// **'Ən populyar menyular (bu ay)'**
  String get statsTopMenus;

  /// No description provided for @statsFailureReasons.
  ///
  /// In az, this message translates to:
  /// **'Uğursuzluq səbəbləri (30 gün)'**
  String get statsFailureReasons;

  /// No description provided for @statsNoData.
  ///
  /// In az, this message translates to:
  /// **'Məlumat yoxdur'**
  String get statsNoData;

  /// No description provided for @statsRestricted.
  ///
  /// In az, this message translates to:
  /// **'Statistika yalnız sahibkar və menecerlər üçündür.'**
  String get statsRestricted;

  /// No description provided for @staffTitle.
  ///
  /// In az, this message translates to:
  /// **'Əməkdaşlar'**
  String get staffTitle;

  /// No description provided for @staffEmpty.
  ///
  /// In az, this message translates to:
  /// **'Əməkdaş tapılmadı'**
  String get staffEmpty;

  /// No description provided for @staffBranches.
  ///
  /// In az, this message translates to:
  /// **'Filiallar'**
  String get staffBranches;

  /// No description provided for @staffLastLogin.
  ///
  /// In az, this message translates to:
  /// **'Son giriş: {date}'**
  String staffLastLogin(String date);

  /// No description provided for @staffNeverLoggedIn.
  ///
  /// In az, this message translates to:
  /// **'Hələ daxil olmayıb'**
  String get staffNeverLoggedIn;

  /// No description provided for @staffStatusACTIVE.
  ///
  /// In az, this message translates to:
  /// **'Aktiv'**
  String get staffStatusACTIVE;

  /// No description provided for @staffStatusSUSPENDED.
  ///
  /// In az, this message translates to:
  /// **'Dayandırılıb'**
  String get staffStatusSUSPENDED;

  /// No description provided for @staffStatusDISABLED.
  ///
  /// In az, this message translates to:
  /// **'Deaktiv'**
  String get staffStatusDISABLED;

  /// No description provided for @staffReadOnlyNote.
  ///
  /// In az, this message translates to:
  /// **'Əməkdaşların əlavə edilməsi və dəyişdirilməsi platforma administratoru tərəfindən edilir.'**
  String get staffReadOnlyNote;

  /// No description provided for @staffSearch.
  ///
  /// In az, this message translates to:
  /// **'Ad və ya telefon'**
  String get staffSearch;

  /// No description provided for @notificationsTitle.
  ///
  /// In az, this message translates to:
  /// **'Bildirişlər'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmpty.
  ///
  /// In az, this message translates to:
  /// **'Bildiriş yoxdur'**
  String get notificationsEmpty;

  /// No description provided for @moreTitle.
  ///
  /// In az, this message translates to:
  /// **'Digər'**
  String get moreTitle;

  /// No description provided for @profileTitle.
  ///
  /// In az, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @profileRole.
  ///
  /// In az, this message translates to:
  /// **'Vəzifə'**
  String get profileRole;

  /// No description provided for @profileRestaurant.
  ///
  /// In az, this message translates to:
  /// **'Restoran'**
  String get profileRestaurant;

  /// No description provided for @profileLanguage.
  ///
  /// In az, this message translates to:
  /// **'Dil'**
  String get profileLanguage;

  /// No description provided for @profileLogout.
  ///
  /// In az, this message translates to:
  /// **'Hesabdan çıx'**
  String get profileLogout;

  /// No description provided for @profileLogoutConfirm.
  ///
  /// In az, this message translates to:
  /// **'Hesabdan çıxmaq istəyirsiniz?'**
  String get profileLogoutConfirm;

  /// No description provided for @languageAz.
  ///
  /// In az, this message translates to:
  /// **'Azərbaycan dili'**
  String get languageAz;

  /// No description provided for @languageEn.
  ///
  /// In az, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @languageRu.
  ///
  /// In az, this message translates to:
  /// **'Русский'**
  String get languageRu;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['az', 'en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'az':
      return AppLocalizationsAz();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
