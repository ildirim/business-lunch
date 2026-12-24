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
  /// **'Business Lunch'**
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

  /// No description provided for @commonContinue.
  ///
  /// In az, this message translates to:
  /// **'Davam et'**
  String get commonContinue;

  /// No description provided for @commonSave.
  ///
  /// In az, this message translates to:
  /// **'Yadda saxla'**
  String get commonSave;

  /// No description provided for @commonClose.
  ///
  /// In az, this message translates to:
  /// **'Bağla'**
  String get commonClose;

  /// No description provided for @commonConfirm.
  ///
  /// In az, this message translates to:
  /// **'Təsdiqlə'**
  String get commonConfirm;

  /// No description provided for @commonSeeAll.
  ///
  /// In az, this message translates to:
  /// **'Hamısı'**
  String get commonSeeAll;

  /// No description provided for @commonUnlimited.
  ///
  /// In az, this message translates to:
  /// **'Limitsiz'**
  String get commonUnlimited;

  /// No description provided for @commonOptional.
  ///
  /// In az, this message translates to:
  /// **'İstəyə bağlı'**
  String get commonOptional;

  /// No description provided for @commonApply.
  ///
  /// In az, this message translates to:
  /// **'Tətbiq et'**
  String get commonApply;

  /// No description provided for @commonReset.
  ///
  /// In az, this message translates to:
  /// **'Sıfırla'**
  String get commonReset;

  /// No description provided for @commonNext.
  ///
  /// In az, this message translates to:
  /// **'Növbəti'**
  String get commonNext;

  /// No description provided for @commonSkip.
  ///
  /// In az, this message translates to:
  /// **'Keç'**
  String get commonSkip;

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

  /// No description provided for @commonLoadMore.
  ///
  /// In az, this message translates to:
  /// **'Daha çox'**
  String get commonLoadMore;

  /// No description provided for @commonNothingHere.
  ///
  /// In az, this message translates to:
  /// **'Hələ heç nə yoxdur'**
  String get commonNothingHere;

  /// No description provided for @navHome.
  ///
  /// In az, this message translates to:
  /// **'Əsas'**
  String get navHome;

  /// No description provided for @navDiscover.
  ///
  /// In az, this message translates to:
  /// **'Restoranlar'**
  String get navDiscover;

  /// No description provided for @navPlans.
  ///
  /// In az, this message translates to:
  /// **'Abunəlik'**
  String get navPlans;

  /// No description provided for @navHistory.
  ///
  /// In az, this message translates to:
  /// **'Tarixçə'**
  String get navHistory;

  /// No description provided for @navProfile.
  ///
  /// In az, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @onboardingTitle1.
  ///
  /// In az, this message translates to:
  /// **'Hər iş günü nahar'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In az, this message translates to:
  /// **'Bir abunəlik ilə tərəfdaş restoranlarda nahar edin.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In az, this message translates to:
  /// **'Yaxınlıqdakı restoranlar'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In az, this message translates to:
  /// **'Planınıza daxil olan menyuları xəritədə tapın.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In az, this message translates to:
  /// **'QR kod ilə ödəniş'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In az, this message translates to:
  /// **'Restoranda QR kodu göstərin — kassir onu skan edir.'**
  String get onboardingBody3;

  /// No description provided for @onboardingStart.
  ///
  /// In az, this message translates to:
  /// **'Başlayaq'**
  String get onboardingStart;

  /// No description provided for @loginTitle.
  ///
  /// In az, this message translates to:
  /// **'Daxil olun'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In az, this message translates to:
  /// **'Hesabınıza daxil olun'**
  String get loginSubtitle;

  /// No description provided for @loginIdentifierLabel.
  ///
  /// In az, this message translates to:
  /// **'E-poçt və ya telefon'**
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

  /// No description provided for @loginNoAccount.
  ///
  /// In az, this message translates to:
  /// **'Hesabınız yoxdur?'**
  String get loginNoAccount;

  /// No description provided for @loginCreateAccount.
  ///
  /// In az, this message translates to:
  /// **'Qeydiyyatdan keçin'**
  String get loginCreateAccount;

  /// No description provided for @registerTitle.
  ///
  /// In az, this message translates to:
  /// **'Qeydiyyat'**
  String get registerTitle;

  /// No description provided for @registerTypePersonal.
  ///
  /// In az, this message translates to:
  /// **'Şəxsi'**
  String get registerTypePersonal;

  /// No description provided for @registerTypeCorporate.
  ///
  /// In az, this message translates to:
  /// **'Korporativ'**
  String get registerTypeCorporate;

  /// No description provided for @registerCorporateHint.
  ///
  /// In az, this message translates to:
  /// **'Şirkətinizin e-poçtunuza göndərdiyi dəvət kodunu daxil edin. Kod yalnız həmin e-poçt ilə işləyir.'**
  String get registerCorporateHint;

  /// No description provided for @fullNameLabel.
  ///
  /// In az, this message translates to:
  /// **'Ad və soyad'**
  String get fullNameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In az, this message translates to:
  /// **'Telefon nömrəsi'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In az, this message translates to:
  /// **'+994501234567'**
  String get phoneHint;

  /// No description provided for @emailLabel.
  ///
  /// In az, this message translates to:
  /// **'E-poçt'**
  String get emailLabel;

  /// No description provided for @invitationCodeLabel.
  ///
  /// In az, this message translates to:
  /// **'Dəvət kodu'**
  String get invitationCodeLabel;

  /// No description provided for @passwordHint.
  ///
  /// In az, this message translates to:
  /// **'Ən azı 10 simvol, hərf və rəqəm'**
  String get passwordHint;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In az, this message translates to:
  /// **'Şifrənin təkrarı'**
  String get confirmPasswordLabel;

  /// No description provided for @registerButton.
  ///
  /// In az, this message translates to:
  /// **'Hesab yarat'**
  String get registerButton;

  /// No description provided for @registerHaveAccount.
  ///
  /// In az, this message translates to:
  /// **'Artıq hesabınız var?'**
  String get registerHaveAccount;

  /// No description provided for @forgotTitle.
  ///
  /// In az, this message translates to:
  /// **'Şifrənin bərpası'**
  String get forgotTitle;

  /// No description provided for @forgotBody.
  ///
  /// In az, this message translates to:
  /// **'E-poçt və ya telefonunuzu daxil edin. Hesab mövcuddursa, bərpa kodu göndəriləcək.'**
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

  /// No description provided for @newPasswordLabel.
  ///
  /// In az, this message translates to:
  /// **'Yeni şifrə'**
  String get newPasswordLabel;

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

  /// No description provided for @verifyTitle.
  ///
  /// In az, this message translates to:
  /// **'Təsdiqləmə'**
  String get verifyTitle;

  /// No description provided for @verifyEmail.
  ///
  /// In az, this message translates to:
  /// **'E-poçtu təsdiqlə'**
  String get verifyEmail;

  /// No description provided for @verifyPhone.
  ///
  /// In az, this message translates to:
  /// **'Telefonu təsdiqlə'**
  String get verifyPhone;

  /// No description provided for @verifyCodeSent.
  ///
  /// In az, this message translates to:
  /// **'Kod {destination} ünvanına göndərildi'**
  String verifyCodeSent(String destination);

  /// No description provided for @verifyCodeLabel.
  ///
  /// In az, this message translates to:
  /// **'6 rəqəmli kod'**
  String get verifyCodeLabel;

  /// No description provided for @verifySendCode.
  ///
  /// In az, this message translates to:
  /// **'Kodu göndər'**
  String get verifySendCode;

  /// No description provided for @verified.
  ///
  /// In az, this message translates to:
  /// **'Təsdiqlənib'**
  String get verified;

  /// No description provided for @notVerified.
  ///
  /// In az, this message translates to:
  /// **'Təsdiqlənməyib'**
  String get notVerified;

  /// No description provided for @verifySuccess.
  ///
  /// In az, this message translates to:
  /// **'Uğurla təsdiqləndi'**
  String get verifySuccess;

  /// No description provided for @validationRequired.
  ///
  /// In az, this message translates to:
  /// **'Bu sahə məcburidir'**
  String get validationRequired;

  /// No description provided for @validationEmail.
  ///
  /// In az, this message translates to:
  /// **'Düzgün e-poçt daxil edin'**
  String get validationEmail;

  /// No description provided for @validationPhone.
  ///
  /// In az, this message translates to:
  /// **'Nömrəni beynəlxalq formatda daxil edin: +994…'**
  String get validationPhone;

  /// No description provided for @validationPassword.
  ///
  /// In az, this message translates to:
  /// **'Ən azı 10 simvol, hərf və rəqəm olmalıdır'**
  String get validationPassword;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In az, this message translates to:
  /// **'Şifrələr uyğun gəlmir'**
  String get validationPasswordMismatch;

  /// No description provided for @validationInvitationCode.
  ///
  /// In az, this message translates to:
  /// **'Kod 10 simvoldan ibarətdir'**
  String get validationInvitationCode;

  /// No description provided for @validationCode.
  ///
  /// In az, this message translates to:
  /// **'6 rəqəmli kodu daxil edin'**
  String get validationCode;

  /// No description provided for @deviceTitle.
  ///
  /// In az, this message translates to:
  /// **'Bu cihazı təsdiqləyin'**
  String get deviceTitle;

  /// No description provided for @deviceBody.
  ///
  /// In az, this message translates to:
  /// **'Təhlükəsizlik üçün hesab yalnız bir cihazda aktiv ola bilər. Davam etsəniz, digər cihazlarda hesabdan çıxış ediləcək.'**
  String get deviceBody;

  /// No description provided for @deviceWhy.
  ///
  /// In az, this message translates to:
  /// **'Bu, QR kodların başqa telefondan istifadəsinin qarşısını alır.'**
  String get deviceWhy;

  /// No description provided for @deviceBindButton.
  ///
  /// In az, this message translates to:
  /// **'Bu cihazı istifadə et'**
  String get deviceBindButton;

  /// No description provided for @deviceSignOutInstead.
  ///
  /// In az, this message translates to:
  /// **'Hesabdan çıx'**
  String get deviceSignOutInstead;

  /// No description provided for @noticeSessionRevoked.
  ///
  /// In az, this message translates to:
  /// **'Hesabınız başqa cihazda aktivləşdirildi, buna görə bu cihazda çıxış edildi.'**
  String get noticeSessionRevoked;

  /// No description provided for @noticeSessionExpired.
  ///
  /// In az, this message translates to:
  /// **'Sessiyanın müddəti bitdi. Yenidən daxil olun.'**
  String get noticeSessionExpired;

  /// No description provided for @noticeAccountInactive.
  ///
  /// In az, this message translates to:
  /// **'Hesabınız deaktiv edilib. Dəstək xidməti ilə əlaqə saxlayın.'**
  String get noticeAccountInactive;

  /// No description provided for @homeGreeting.
  ///
  /// In az, this message translates to:
  /// **'Salam, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeNoSubscriptionTitle.
  ///
  /// In az, this message translates to:
  /// **'Aktiv abunəlik yoxdur'**
  String get homeNoSubscriptionTitle;

  /// No description provided for @homeNoSubscriptionBody.
  ///
  /// In az, this message translates to:
  /// **'Nahar etmək üçün plan seçin.'**
  String get homeNoSubscriptionBody;

  /// No description provided for @homeChoosePlan.
  ///
  /// In az, this message translates to:
  /// **'Plan seç'**
  String get homeChoosePlan;

  /// No description provided for @homeValidUntil.
  ///
  /// In az, this message translates to:
  /// **'{date} tarixinədək'**
  String homeValidUntil(String date);

  /// No description provided for @homeRemainingToday.
  ///
  /// In az, this message translates to:
  /// **'Bu gün'**
  String get homeRemainingToday;

  /// No description provided for @homeRemainingMonth.
  ///
  /// In az, this message translates to:
  /// **'Bu ay'**
  String get homeRemainingMonth;

  /// No description provided for @homeRemainingTotal.
  ///
  /// In az, this message translates to:
  /// **'Cəmi'**
  String get homeRemainingTotal;

  /// No description provided for @homeLunchesLeft.
  ///
  /// In az, this message translates to:
  /// **'Qalan naharlar'**
  String get homeLunchesLeft;

  /// No description provided for @homeTodayAvailability.
  ///
  /// In az, this message translates to:
  /// **'Bu günkü nahar'**
  String get homeTodayAvailability;

  /// No description provided for @homeServingNow.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, =0{Hazırda planınıza daxil nahar verilmir} other{{count} restoranda indi nahar var}}'**
  String homeServingNow(int count);

  /// No description provided for @homeNoLunchToday.
  ///
  /// In az, this message translates to:
  /// **'Bu günkü limitiniz bitib'**
  String get homeNoLunchToday;

  /// No description provided for @homeGetLunch.
  ///
  /// In az, this message translates to:
  /// **'Nahar üçün QR'**
  String get homeGetLunch;

  /// No description provided for @homeNearby.
  ///
  /// In az, this message translates to:
  /// **'Yaxınlıqda'**
  String get homeNearby;

  /// No description provided for @homeRecommended.
  ///
  /// In az, this message translates to:
  /// **'Tövsiyə olunur'**
  String get homeRecommended;

  /// No description provided for @homeRecommendedHint.
  ///
  /// In az, this message translates to:
  /// **'Planınıza daxil olan və indi nahar verən restoranlar'**
  String get homeRecommendedHint;

  /// No description provided for @homeRecent.
  ///
  /// In az, this message translates to:
  /// **'Son ziyarətlər'**
  String get homeRecent;

  /// No description provided for @homePendingPayment.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş gözlənilir'**
  String get homePendingPayment;

  /// No description provided for @homeLocationOff.
  ///
  /// In az, this message translates to:
  /// **'Yaxınlıqdakı restoranları görmək üçün məkana icazə verin.'**
  String get homeLocationOff;

  /// No description provided for @discoverTitle.
  ///
  /// In az, this message translates to:
  /// **'Restoranlar'**
  String get discoverTitle;

  /// No description provided for @discoverSearchHint.
  ///
  /// In az, this message translates to:
  /// **'Restoran adı'**
  String get discoverSearchHint;

  /// No description provided for @discoverList.
  ///
  /// In az, this message translates to:
  /// **'Siyahı'**
  String get discoverList;

  /// No description provided for @discoverMap.
  ///
  /// In az, this message translates to:
  /// **'Xəritə'**
  String get discoverMap;

  /// No description provided for @discoverEligibleOnly.
  ///
  /// In az, this message translates to:
  /// **'Planıma daxil olanlar'**
  String get discoverEligibleOnly;

  /// No description provided for @discoverAvailableNow.
  ///
  /// In az, this message translates to:
  /// **'İndi nahar verir'**
  String get discoverAvailableNow;

  /// No description provided for @discoverSort.
  ///
  /// In az, this message translates to:
  /// **'Sıralama'**
  String get discoverSort;

  /// No description provided for @discoverSortDistance.
  ///
  /// In az, this message translates to:
  /// **'Məsafəyə görə'**
  String get discoverSortDistance;

  /// No description provided for @discoverSortName.
  ///
  /// In az, this message translates to:
  /// **'Ada görə'**
  String get discoverSortName;

  /// No description provided for @discoverRadius.
  ///
  /// In az, this message translates to:
  /// **'Radius: {km} km'**
  String discoverRadius(String km);

  /// No description provided for @discoverAreaNearMe.
  ///
  /// In az, this message translates to:
  /// **'Yaxınlığımda'**
  String get discoverAreaNearMe;

  /// No description provided for @discoverAreaCity.
  ///
  /// In az, this message translates to:
  /// **'Şəhər'**
  String get discoverAreaCity;

  /// No description provided for @discoverAreaMap.
  ///
  /// In az, this message translates to:
  /// **'Xəritədə seçilmiş ərazi'**
  String get discoverAreaMap;

  /// No description provided for @discoverSearchThisArea.
  ///
  /// In az, this message translates to:
  /// **'Bu ərazidə axtar'**
  String get discoverSearchThisArea;

  /// No description provided for @discoverCityHint.
  ///
  /// In az, this message translates to:
  /// **'Məs. Bakı'**
  String get discoverCityHint;

  /// No description provided for @discoverEmpty.
  ///
  /// In az, this message translates to:
  /// **'Restoran tapılmadı'**
  String get discoverEmpty;

  /// No description provided for @discoverEmptyBody.
  ///
  /// In az, this message translates to:
  /// **'Filtrləri dəyişin və ya radiusu artırın.'**
  String get discoverEmptyBody;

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

  /// No description provided for @eligibleMenus.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, =0{Planınıza daxil menyu yoxdur} other{Planınızda {count} menyu}}'**
  String eligibleMenus(int count);

  /// No description provided for @servingNow.
  ///
  /// In az, this message translates to:
  /// **'İndi nahar verir'**
  String get servingNow;

  /// No description provided for @notServingNow.
  ///
  /// In az, this message translates to:
  /// **'İndi nahar vermir'**
  String get notServingNow;

  /// No description provided for @branchesCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, =1{1 filial} other{{count} filial}}'**
  String branchesCount(int count);

  /// No description provided for @lunchHours.
  ///
  /// In az, this message translates to:
  /// **'Nahar: {start}–{end}'**
  String lunchHours(String start, String end);

  /// No description provided for @restaurantBranches.
  ///
  /// In az, this message translates to:
  /// **'Filiallar'**
  String get restaurantBranches;

  /// No description provided for @branchOpeningHours.
  ///
  /// In az, this message translates to:
  /// **'İş saatları'**
  String get branchOpeningHours;

  /// No description provided for @branchMenus.
  ///
  /// In az, this message translates to:
  /// **'Nahar menyuları'**
  String get branchMenus;

  /// No description provided for @branchNoMenus.
  ///
  /// In az, this message translates to:
  /// **'Bu filialda hələ menyu yoxdur'**
  String get branchNoMenus;

  /// No description provided for @branchNoLunch.
  ///
  /// In az, this message translates to:
  /// **'Bu filial hazırda nahar vermir'**
  String get branchNoLunch;

  /// No description provided for @menuIncluded.
  ///
  /// In az, this message translates to:
  /// **'Planınıza daxildir'**
  String get menuIncluded;

  /// No description provided for @menuUpgradeRequired.
  ///
  /// In az, this message translates to:
  /// **'Plan yüksəltməsi lazımdır'**
  String get menuUpgradeRequired;

  /// No description provided for @menuSubscriptionRequired.
  ///
  /// In az, this message translates to:
  /// **'Abunəlik lazımdır'**
  String get menuSubscriptionRequired;

  /// No description provided for @menuUnavailable.
  ///
  /// In az, this message translates to:
  /// **'Hazırda mövcud deyil'**
  String get menuUnavailable;

  /// No description provided for @reasonRestaurantInactive.
  ///
  /// In az, this message translates to:
  /// **'Restoran müvəqqəti fəaliyyət göstərmir'**
  String get reasonRestaurantInactive;

  /// No description provided for @reasonBranchInactive.
  ///
  /// In az, this message translates to:
  /// **'Filial bağlıdır'**
  String get reasonBranchInactive;

  /// No description provided for @reasonLunchNotOffered.
  ///
  /// In az, this message translates to:
  /// **'Filial hazırda nahar vermir'**
  String get reasonLunchNotOffered;

  /// No description provided for @reasonMenuInactive.
  ///
  /// In az, this message translates to:
  /// **'Menyu deaktivdir'**
  String get reasonMenuInactive;

  /// No description provided for @reasonNotYetValid.
  ///
  /// In az, this message translates to:
  /// **'Menyu hələ başlamayıb'**
  String get reasonNotYetValid;

  /// No description provided for @reasonExpired.
  ///
  /// In az, this message translates to:
  /// **'Menyunun müddəti bitib'**
  String get reasonExpired;

  /// No description provided for @reasonNotServedToday.
  ///
  /// In az, this message translates to:
  /// **'Bu gün verilmir'**
  String get reasonNotServedToday;

  /// No description provided for @reasonOutsideHours.
  ///
  /// In az, this message translates to:
  /// **'Nahar saatlarından kənar'**
  String get reasonOutsideHours;

  /// No description provided for @menuItems.
  ///
  /// In az, this message translates to:
  /// **'Menyuya daxildir'**
  String get menuItems;

  /// No description provided for @menuRegularPrice.
  ///
  /// In az, this message translates to:
  /// **'Dəyəri'**
  String get menuRegularPrice;

  /// No description provided for @menuServedOn.
  ///
  /// In az, this message translates to:
  /// **'Verilir: {days}, {start}–{end}'**
  String menuServedOn(String days, String start, String end);

  /// No description provided for @menuGetQr.
  ///
  /// In az, this message translates to:
  /// **'Bu menyu üçün QR'**
  String get menuGetQr;

  /// No description provided for @menuNotIncludedExplanation.
  ///
  /// In az, this message translates to:
  /// **'Bu menyu \"{plan}\" planınıza daxil deyil. Onu almaq üçün aşağıdakı planlardan birinə keçin.'**
  String menuNotIncludedExplanation(String plan);

  /// No description provided for @menuNoSubscriptionExplanation.
  ///
  /// In az, this message translates to:
  /// **'Nahar almaq üçün bu menyunu daxil edən plana abunə olun.'**
  String get menuNoSubscriptionExplanation;

  /// No description provided for @menuUpgradeOptions.
  ///
  /// In az, this message translates to:
  /// **'Bu menyunu daxil edən planlar'**
  String get menuUpgradeOptions;

  /// No description provided for @menuNoUpgradeOptions.
  ///
  /// In az, this message translates to:
  /// **'Hazırda bu menyunu daxil edən satışda plan yoxdur.'**
  String get menuNoUpgradeOptions;

  /// No description provided for @menuSelect.
  ///
  /// In az, this message translates to:
  /// **'Menyu seçin'**
  String get menuSelect;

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

  /// No description provided for @everyDay.
  ///
  /// In az, this message translates to:
  /// **'Hər gün'**
  String get everyDay;

  /// No description provided for @qrTitle.
  ///
  /// In az, this message translates to:
  /// **'Nahar QR kodu'**
  String get qrTitle;

  /// No description provided for @qrLocating.
  ///
  /// In az, this message translates to:
  /// **'Məkanınız müəyyən edilir…'**
  String get qrLocating;

  /// No description provided for @qrGenerating.
  ///
  /// In az, this message translates to:
  /// **'Təhlükəsiz kod yaradılır…'**
  String get qrGenerating;

  /// No description provided for @qrShowToStaff.
  ///
  /// In az, this message translates to:
  /// **'Kodu kassirə göstərin'**
  String get qrShowToStaff;

  /// No description provided for @qrExpiresIn.
  ///
  /// In az, this message translates to:
  /// **'{seconds} saniyə etibarlıdır'**
  String qrExpiresIn(int seconds);

  /// No description provided for @qrExpired.
  ///
  /// In az, this message translates to:
  /// **'Kodun müddəti bitdi'**
  String get qrExpired;

  /// No description provided for @qrGenerateAgain.
  ///
  /// In az, this message translates to:
  /// **'Yeni kod yarat'**
  String get qrGenerateAgain;

  /// No description provided for @qrAutoRefreshed.
  ///
  /// In az, this message translates to:
  /// **'Kod avtomatik yeniləndi'**
  String get qrAutoRefreshed;

  /// No description provided for @qrRefreshLimitReached.
  ///
  /// In az, this message translates to:
  /// **'Kod avtomatik yenilənmir. Hazır olanda yeni kod yaradın.'**
  String get qrRefreshLimitReached;

  /// No description provided for @qrScanned.
  ///
  /// In az, this message translates to:
  /// **'Kassir təsdiqləyir…'**
  String get qrScanned;

  /// No description provided for @qrRedeemedTitle.
  ///
  /// In az, this message translates to:
  /// **'Nuş olsun!'**
  String get qrRedeemedTitle;

  /// No description provided for @qrRedeemedBody.
  ///
  /// In az, this message translates to:
  /// **'Nahar qeydə alındı.'**
  String get qrRedeemedBody;

  /// No description provided for @qrSecurityNote.
  ///
  /// In az, this message translates to:
  /// **'Kod 30 saniyə etibarlıdır, yalnız bir dəfə istifadə olunur və yalnız bu filialda işləyir.'**
  String get qrSecurityNote;

  /// No description provided for @qrDone.
  ///
  /// In az, this message translates to:
  /// **'Hazırdır'**
  String get qrDone;

  /// No description provided for @qrPreparing.
  ///
  /// In az, this message translates to:
  /// **'Hazırlanır'**
  String get qrPreparing;

  /// No description provided for @locationDisabled.
  ///
  /// In az, this message translates to:
  /// **'GPS söndürülüb. Məkan xidmətlərini aktiv edin.'**
  String get locationDisabled;

  /// No description provided for @locationDenied.
  ///
  /// In az, this message translates to:
  /// **'Məkana icazə verilmədi. Nahar üçün restoranda olduğunuzu təsdiqləməliyik.'**
  String get locationDenied;

  /// No description provided for @locationDeniedForever.
  ///
  /// In az, this message translates to:
  /// **'Məkan icazəsi bağlıdır. Tətbiq ayarlarından icazə verin.'**
  String get locationDeniedForever;

  /// No description provided for @locationUnavailable.
  ///
  /// In az, this message translates to:
  /// **'Məkan müəyyən edilə bilmədi. Açıq yerə keçib yenidən cəhd edin.'**
  String get locationUnavailable;

  /// No description provided for @locationAccuracy.
  ///
  /// In az, this message translates to:
  /// **'Məkan dəqiqliyi kifayət deyil. Bir az gözləyib yenidən cəhd edin.'**
  String get locationAccuracy;

  /// No description provided for @locationTooFar.
  ///
  /// In az, this message translates to:
  /// **'Restorandan çox uzaqsınız ({distance}). Filialın 200 metrliyində olmalısınız.'**
  String locationTooFar(String distance);

  /// No description provided for @locationMocked.
  ///
  /// In az, this message translates to:
  /// **'Saxta məkan aşkarlandı. Məkan saxtalaşdırma tətbiqlərini söndürün.'**
  String get locationMocked;

  /// No description provided for @locationStale.
  ///
  /// In az, this message translates to:
  /// **'Məkan məlumatı köhnədir. Yenidən cəhd edin.'**
  String get locationStale;

  /// No description provided for @locationRejected.
  ///
  /// In az, this message translates to:
  /// **'Məkanınız təsdiqlənmədi. Cihazın saatını və GPS-i yoxlayın.'**
  String get locationRejected;

  /// No description provided for @errorNoInternet.
  ///
  /// In az, this message translates to:
  /// **'İnternet bağlantısı yoxdur. Bağlantını yoxlayın.'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In az, this message translates to:
  /// **'Server cavab vermir. Bir az sonra yenidən cəhd edin.'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In az, this message translates to:
  /// **'Serverdə xəta baş verdi. Bir az sonra yenidən cəhd edin.'**
  String get errorServer;

  /// No description provided for @errorUnauthorized.
  ///
  /// In az, this message translates to:
  /// **'Yenidən daxil olmalısınız.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In az, this message translates to:
  /// **'Bu əməliyyata icazəniz yoxdur.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In az, this message translates to:
  /// **'Məlumat tapılmadı.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In az, this message translates to:
  /// **'Əməliyyat artıq icra olunub.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In az, this message translates to:
  /// **'Daxil edilən məlumatları yoxlayın.'**
  String get errorValidation;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In az, this message translates to:
  /// **'Çox sayda cəhd. Bir dəqiqə gözləyin.'**
  String get errorTooManyRequests;

  /// No description provided for @errorUnknown.
  ///
  /// In az, this message translates to:
  /// **'Gözlənilməz xəta baş verdi.'**
  String get errorUnknown;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In az, this message translates to:
  /// **'E-poçt/telefon və ya şifrə yanlışdır.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorAccountExists.
  ///
  /// In az, this message translates to:
  /// **'Bu e-poçt və ya telefonla hesab artıq mövcuddur.'**
  String get errorAccountExists;

  /// No description provided for @errorInvalidInvitation.
  ///
  /// In az, this message translates to:
  /// **'Dəvət kodu yanlışdır, müddəti bitib və ya başqa e-poçt üçündür.'**
  String get errorInvalidInvitation;

  /// No description provided for @errorCompanyInactive.
  ///
  /// In az, this message translates to:
  /// **'Şirkət hesabı aktiv deyil.'**
  String get errorCompanyInactive;

  /// No description provided for @errorAlreadyMember.
  ///
  /// In az, this message translates to:
  /// **'Siz artıq şirkət üzvüsünüz.'**
  String get errorAlreadyMember;

  /// No description provided for @errorDeviceNotVerified.
  ///
  /// In az, this message translates to:
  /// **'Bu cihaz hesabınız üçün təsdiqlənməyib. Cihazı yenidən təsdiqləyin.'**
  String get errorDeviceNotVerified;

  /// No description provided for @errorReauthFailed.
  ///
  /// In az, this message translates to:
  /// **'Şifrə yanlışdır.'**
  String get errorReauthFailed;

  /// No description provided for @errorNoActiveSubscription.
  ///
  /// In az, this message translates to:
  /// **'Aktiv abunəliyiniz yoxdur və ya müddəti bitib.'**
  String get errorNoActiveSubscription;

  /// No description provided for @errorMenuNotInPlan.
  ///
  /// In az, this message translates to:
  /// **'Bu menyu abunəliyinizə daxil deyil.'**
  String get errorMenuNotInPlan;

  /// No description provided for @errorMenuNotAtBranch.
  ///
  /// In az, this message translates to:
  /// **'Bu menyu seçilmiş filialda verilmir.'**
  String get errorMenuNotAtBranch;

  /// No description provided for @errorLunchNotAvailable.
  ///
  /// In az, this message translates to:
  /// **'Bu nahar hazırda mövcud deyil.'**
  String get errorLunchNotAvailable;

  /// No description provided for @errorDailyLimit.
  ///
  /// In az, this message translates to:
  /// **'Bu günkü nahar limitiniz bitib.'**
  String get errorDailyLimit;

  /// No description provided for @errorMonthlyLimit.
  ///
  /// In az, this message translates to:
  /// **'Bu ayın nahar limiti bitib.'**
  String get errorMonthlyLimit;

  /// No description provided for @errorTotalLimit.
  ///
  /// In az, this message translates to:
  /// **'Abunəliyin bütün naharlarından istifadə edilib.'**
  String get errorTotalLimit;

  /// No description provided for @errorQrExpired.
  ///
  /// In az, this message translates to:
  /// **'QR kodun müddəti bitib. Yeni kod yaradın.'**
  String get errorQrExpired;

  /// No description provided for @errorSubscriptionActive.
  ///
  /// In az, this message translates to:
  /// **'Artıq aktiv abunəliyiniz var.'**
  String get errorSubscriptionActive;

  /// No description provided for @errorPlanNotAvailable.
  ///
  /// In az, this message translates to:
  /// **'Bu plan hazırda satışda deyil.'**
  String get errorPlanNotAvailable;

  /// No description provided for @errorCompanyBilling.
  ///
  /// In az, this message translates to:
  /// **'Şirkətinizin ödəniş hesabı hələ hazır deyil. Şirkət administratoru ilə əlaqə saxlayın.'**
  String get errorCompanyBilling;

  /// No description provided for @errorInvalidResetToken.
  ///
  /// In az, this message translates to:
  /// **'Bərpa kodu yanlışdır və ya müddəti bitib.'**
  String get errorInvalidResetToken;

  /// No description provided for @errorInvalidVerificationCode.
  ///
  /// In az, this message translates to:
  /// **'Kod yanlışdır və ya müddəti bitib.'**
  String get errorInvalidVerificationCode;

  /// No description provided for @errorAlreadyVerified.
  ///
  /// In az, this message translates to:
  /// **'Artıq təsdiqlənib.'**
  String get errorAlreadyVerified;

  /// No description provided for @errorTooManyCodes.
  ///
  /// In az, this message translates to:
  /// **'Çox sayda kod istənilib. Sonra yenidən cəhd edin.'**
  String get errorTooManyCodes;

  /// No description provided for @errorPaymentProvider.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş xidməti əlçatan deyil. Pul tutulmayıb, yenidən cəhd edin.'**
  String get errorPaymentProvider;

  /// No description provided for @errorNoPendingPurchase.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş gözləyən alış yoxdur.'**
  String get errorNoPendingPurchase;

  /// No description provided for @errorEmailLocked.
  ///
  /// In az, this message translates to:
  /// **'Şirkət üzvləri e-poçtu dəyişə bilməz.'**
  String get errorEmailLocked;

  /// No description provided for @promoNotFound.
  ///
  /// In az, this message translates to:
  /// **'Belə promo kod yoxdur.'**
  String get promoNotFound;

  /// No description provided for @promoInactive.
  ///
  /// In az, this message translates to:
  /// **'Promo kod aktiv deyil.'**
  String get promoInactive;

  /// No description provided for @promoNotStarted.
  ///
  /// In az, this message translates to:
  /// **'Promo kod hələ qüvvədə deyil.'**
  String get promoNotStarted;

  /// No description provided for @promoExpired.
  ///
  /// In az, this message translates to:
  /// **'Promo kodun müddəti bitib.'**
  String get promoExpired;

  /// No description provided for @promoNotApplicable.
  ///
  /// In az, this message translates to:
  /// **'Promo kod bu plana aid deyil.'**
  String get promoNotApplicable;

  /// No description provided for @promoCurrency.
  ///
  /// In az, this message translates to:
  /// **'Promo kod bu valyutaya aid deyil.'**
  String get promoCurrency;

  /// No description provided for @promoMinPurchase.
  ///
  /// In az, this message translates to:
  /// **'Plan qiyməti minimum məbləğdən aşağıdır.'**
  String get promoMinPurchase;

  /// No description provided for @promoUsageLimit.
  ///
  /// In az, this message translates to:
  /// **'Promo kodun limiti bitib.'**
  String get promoUsageLimit;

  /// No description provided for @promoUserLimit.
  ///
  /// In az, this message translates to:
  /// **'Bu promo koddan artıq istifadə etmisiniz.'**
  String get promoUserLimit;

  /// No description provided for @plansTitle.
  ///
  /// In az, this message translates to:
  /// **'Abunəlik'**
  String get plansTitle;

  /// No description provided for @plansMySubscription.
  ///
  /// In az, this message translates to:
  /// **'Mənim abunəliyim'**
  String get plansMySubscription;

  /// No description provided for @plansAvailable.
  ///
  /// In az, this message translates to:
  /// **'Planlar'**
  String get plansAvailable;

  /// No description provided for @plansCompare.
  ///
  /// In az, this message translates to:
  /// **'Müqayisə et'**
  String get plansCompare;

  /// No description provided for @plansCompareHint.
  ///
  /// In az, this message translates to:
  /// **'Müqayisə üçün ən azı iki plan seçin'**
  String get plansCompareHint;

  /// No description provided for @plansDuration.
  ///
  /// In az, this message translates to:
  /// **'{months, plural, =1{1 ay} other{{months} ay}}'**
  String plansDuration(int months);

  /// No description provided for @plansLimitDaily.
  ///
  /// In az, this message translates to:
  /// **'Gündəlik'**
  String get plansLimitDaily;

  /// No description provided for @plansLimitMonthly.
  ///
  /// In az, this message translates to:
  /// **'Aylıq'**
  String get plansLimitMonthly;

  /// No description provided for @plansLimitTotal.
  ///
  /// In az, this message translates to:
  /// **'Cəmi'**
  String get plansLimitTotal;

  /// No description provided for @plansLunchLimits.
  ///
  /// In az, this message translates to:
  /// **'Nahar limitləri'**
  String get plansLunchLimits;

  /// No description provided for @plansMenuCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, =1{1 menyu} other{{count} menyu}}'**
  String plansMenuCount(int count);

  /// No description provided for @plansIncludedMenus.
  ///
  /// In az, this message translates to:
  /// **'Daxil olan restoranlar və menyular'**
  String get plansIncludedMenus;

  /// No description provided for @plansBuy.
  ///
  /// In az, this message translates to:
  /// **'Bu planı al'**
  String get plansBuy;

  /// No description provided for @plansEmpty.
  ///
  /// In az, this message translates to:
  /// **'Hazırda satışda plan yoxdur'**
  String get plansEmpty;

  /// No description provided for @plansPrice.
  ///
  /// In az, this message translates to:
  /// **'Qiymət'**
  String get plansPrice;

  /// No description provided for @plansDurationLabel.
  ///
  /// In az, this message translates to:
  /// **'Müddət'**
  String get plansDurationLabel;

  /// No description provided for @plansRestaurants.
  ///
  /// In az, this message translates to:
  /// **'Restoranlar'**
  String get plansRestaurants;

  /// No description provided for @plansCurrent.
  ///
  /// In az, this message translates to:
  /// **'Cari plan'**
  String get plansCurrent;

  /// No description provided for @checkoutTitle.
  ///
  /// In az, this message translates to:
  /// **'Alışın təsdiqi'**
  String get checkoutTitle;

  /// No description provided for @checkoutPromoLabel.
  ///
  /// In az, this message translates to:
  /// **'Promo kod'**
  String get checkoutPromoLabel;

  /// No description provided for @checkoutApplyPromo.
  ///
  /// In az, this message translates to:
  /// **'Tətbiq et'**
  String get checkoutApplyPromo;

  /// No description provided for @checkoutPromoApplied.
  ///
  /// In az, this message translates to:
  /// **'Promo kod tətbiq olundu'**
  String get checkoutPromoApplied;

  /// No description provided for @checkoutListPrice.
  ///
  /// In az, this message translates to:
  /// **'Plan qiyməti'**
  String get checkoutListPrice;

  /// No description provided for @checkoutDiscount.
  ///
  /// In az, this message translates to:
  /// **'Endirim'**
  String get checkoutDiscount;

  /// No description provided for @checkoutTotal.
  ///
  /// In az, this message translates to:
  /// **'Cəmi'**
  String get checkoutTotal;

  /// No description provided for @checkoutYouPay.
  ///
  /// In az, this message translates to:
  /// **'Siz ödəyirsiniz'**
  String get checkoutYouPay;

  /// No description provided for @checkoutCompanyPays.
  ///
  /// In az, this message translates to:
  /// **'Şirkət ödəyir'**
  String get checkoutCompanyPays;

  /// No description provided for @checkoutConfirm.
  ///
  /// In az, this message translates to:
  /// **'Ödənişə keç'**
  String get checkoutConfirm;

  /// No description provided for @checkoutConfirmFree.
  ///
  /// In az, this message translates to:
  /// **'Aktivləşdir'**
  String get checkoutConfirmFree;

  /// No description provided for @checkoutNote.
  ///
  /// In az, this message translates to:
  /// **'Abunəlik yalnız ödəniş provayderi ödənişi təsdiqlədikdən sonra aktivləşir.'**
  String get checkoutNote;

  /// No description provided for @checkoutReplacesPending.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş gözləyən əvvəlki alış ləğv ediləcək.'**
  String get checkoutReplacesPending;

  /// No description provided for @paymentTitle.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş'**
  String get paymentTitle;

  /// No description provided for @paymentPending.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş gözlənilir'**
  String get paymentPending;

  /// No description provided for @paymentPendingBody.
  ///
  /// In az, this message translates to:
  /// **'Ödənişi ödəniş səhifəsində tamamlayın. Status avtomatik yenilənəcək.'**
  String get paymentPendingBody;

  /// No description provided for @paymentAwaitingProvider.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş provayderinin təsdiqi gözlənilir.'**
  String get paymentAwaitingProvider;

  /// No description provided for @paymentSucceeded.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş təsdiqləndi'**
  String get paymentSucceeded;

  /// No description provided for @paymentSucceededBody.
  ///
  /// In az, this message translates to:
  /// **'Abunəliyiniz aktivdir. Nuş olsun!'**
  String get paymentSucceededBody;

  /// No description provided for @paymentFailed.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş uğursuz oldu'**
  String get paymentFailed;

  /// No description provided for @paymentFailedBody.
  ///
  /// In az, this message translates to:
  /// **'Pul tutulmayıb. Yenidən cəhd edə bilərsiniz.'**
  String get paymentFailedBody;

  /// No description provided for @paymentCancelled.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş ləğv edildi'**
  String get paymentCancelled;

  /// No description provided for @paymentOpenCheckout.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş səhifəsini aç'**
  String get paymentOpenCheckout;

  /// No description provided for @paymentCheckoutFailed.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş səhifəsi açıla bilmədi.'**
  String get paymentCheckoutFailed;

  /// No description provided for @paymentCancel.
  ///
  /// In az, this message translates to:
  /// **'Alışı ləğv et'**
  String get paymentCancel;

  /// No description provided for @paymentCancelConfirm.
  ///
  /// In az, this message translates to:
  /// **'Alış ləğv edilsin? Ödəniş edilməyəcək.'**
  String get paymentCancelConfirm;

  /// No description provided for @paymentSandbox.
  ///
  /// In az, this message translates to:
  /// **'Test ödənişi (yalnız inkişaf mühiti)'**
  String get paymentSandbox;

  /// No description provided for @paymentSandboxApprove.
  ///
  /// In az, this message translates to:
  /// **'Ödənişi təsdiqlə'**
  String get paymentSandboxApprove;

  /// No description provided for @paymentSandboxDecline.
  ///
  /// In az, this message translates to:
  /// **'Rədd et'**
  String get paymentSandboxDecline;

  /// No description provided for @paymentToHome.
  ///
  /// In az, this message translates to:
  /// **'Əsas səhifəyə'**
  String get paymentToHome;

  /// No description provided for @paymentTryAgain.
  ///
  /// In az, this message translates to:
  /// **'Yenidən al'**
  String get paymentTryAgain;

  /// No description provided for @subscriptionStatusACTIVE.
  ///
  /// In az, this message translates to:
  /// **'Aktiv'**
  String get subscriptionStatusACTIVE;

  /// No description provided for @subscriptionStatusPENDING_PAYMENT.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş gözlənilir'**
  String get subscriptionStatusPENDING_PAYMENT;

  /// No description provided for @subscriptionStatusEXPIRED.
  ///
  /// In az, this message translates to:
  /// **'Müddəti bitib'**
  String get subscriptionStatusEXPIRED;

  /// No description provided for @subscriptionStatusCANCELLED.
  ///
  /// In az, this message translates to:
  /// **'Ləğv edilib'**
  String get subscriptionStatusCANCELLED;

  /// No description provided for @subscriptionStatusSUSPENDED.
  ///
  /// In az, this message translates to:
  /// **'Dayandırılıb'**
  String get subscriptionStatusSUSPENDED;

  /// No description provided for @subscriptionHistory.
  ///
  /// In az, this message translates to:
  /// **'Abunəlik tarixçəsi'**
  String get subscriptionHistory;

  /// No description provided for @subscriptionPeriod.
  ///
  /// In az, this message translates to:
  /// **'{from} – {to}'**
  String subscriptionPeriod(String from, String to);

  /// No description provided for @subscriptionYouPaid.
  ///
  /// In az, this message translates to:
  /// **'Ödədiyiniz'**
  String get subscriptionYouPaid;

  /// No description provided for @subscriptionCompanyShare.
  ///
  /// In az, this message translates to:
  /// **'Şirkətin payı'**
  String get subscriptionCompanyShare;

  /// No description provided for @subscriptionNone.
  ///
  /// In az, this message translates to:
  /// **'Hələ abunəlik yoxdur'**
  String get subscriptionNone;

  /// No description provided for @subscriptionExpiredNotice.
  ///
  /// In az, this message translates to:
  /// **'\"{plan}\" abunəliyinizin müddəti bitib. Davam etmək üçün yeni plan seçin.'**
  String subscriptionExpiredNotice(String plan);

  /// No description provided for @historyTitle.
  ///
  /// In az, this message translates to:
  /// **'Nahar tarixçəsi'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In az, this message translates to:
  /// **'Hələ nahar etməmisiniz'**
  String get historyEmpty;

  /// No description provided for @historyDates.
  ///
  /// In az, this message translates to:
  /// **'Tarix aralığı'**
  String get historyDates;

  /// No description provided for @historyRestaurant.
  ///
  /// In az, this message translates to:
  /// **'Restoran'**
  String get historyRestaurant;

  /// No description provided for @historyAllRestaurants.
  ///
  /// In az, this message translates to:
  /// **'Bütün restoranlar'**
  String get historyAllRestaurants;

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

  /// No description provided for @historyReference.
  ///
  /// In az, this message translates to:
  /// **'Ref: {reference}'**
  String historyReference(String reference);

  /// No description provided for @profileTitle.
  ///
  /// In az, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @profilePersonal.
  ///
  /// In az, this message translates to:
  /// **'Şəxsi məlumatlar'**
  String get profilePersonal;

  /// No description provided for @profileAccountType.
  ///
  /// In az, this message translates to:
  /// **'Hesab növü'**
  String get profileAccountType;

  /// No description provided for @accountTypeB2C.
  ///
  /// In az, this message translates to:
  /// **'Şəxsi'**
  String get accountTypeB2C;

  /// No description provided for @accountTypeB2B.
  ///
  /// In az, this message translates to:
  /// **'Korporativ'**
  String get accountTypeB2B;

  /// No description provided for @profileCompany.
  ///
  /// In az, this message translates to:
  /// **'Şirkət'**
  String get profileCompany;

  /// No description provided for @profilePaymentShare.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş bölgüsü'**
  String get profilePaymentShare;

  /// No description provided for @allocationUSER_PAYS_100.
  ///
  /// In az, this message translates to:
  /// **'100% işçi'**
  String get allocationUSER_PAYS_100;

  /// No description provided for @allocationSPLIT_50_50.
  ///
  /// In az, this message translates to:
  /// **'50% işçi / 50% şirkət'**
  String get allocationSPLIT_50_50;

  /// No description provided for @allocationCOMPANY_PAYS_100.
  ///
  /// In az, this message translates to:
  /// **'100% şirkət'**
  String get allocationCOMPANY_PAYS_100;

  /// No description provided for @allocationDefault.
  ///
  /// In az, this message translates to:
  /// **'Şirkətin standart qaydası'**
  String get allocationDefault;

  /// No description provided for @profileJoinCompany.
  ///
  /// In az, this message translates to:
  /// **'Şirkətə qoşul'**
  String get profileJoinCompany;

  /// No description provided for @profileJoinCompanyHint.
  ///
  /// In az, this message translates to:
  /// **'Şirkətinizin e-poçtunuza göndərdiyi dəvət kodunu daxil edin.'**
  String get profileJoinCompanyHint;

  /// No description provided for @profileJoined.
  ///
  /// In az, this message translates to:
  /// **'Şirkətə qoşuldunuz'**
  String get profileJoined;

  /// No description provided for @profileSubscription.
  ///
  /// In az, this message translates to:
  /// **'Abunəlik'**
  String get profileSubscription;

  /// No description provided for @profileDevices.
  ///
  /// In az, this message translates to:
  /// **'Cihazlar'**
  String get profileDevices;

  /// No description provided for @profileSecurity.
  ///
  /// In az, this message translates to:
  /// **'Təhlükəsizlik'**
  String get profileSecurity;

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

  /// No description provided for @profileEdit.
  ///
  /// In az, this message translates to:
  /// **'Redaktə et'**
  String get profileEdit;

  /// No description provided for @profileSaved.
  ///
  /// In az, this message translates to:
  /// **'Yadda saxlanıldı'**
  String get profileSaved;

  /// No description provided for @profileContactChangeNote.
  ///
  /// In az, this message translates to:
  /// **'E-poçt və ya telefon dəyişsə, onu yenidən təsdiqləməlisiniz.'**
  String get profileContactChangeNote;

  /// No description provided for @devicesTitle.
  ///
  /// In az, this message translates to:
  /// **'Cihazlar'**
  String get devicesTitle;

  /// No description provided for @devicesThis.
  ///
  /// In az, this message translates to:
  /// **'Bu cihaz'**
  String get devicesThis;

  /// No description provided for @devicesActive.
  ///
  /// In az, this message translates to:
  /// **'Aktiv'**
  String get devicesActive;

  /// No description provided for @devicesRevoked.
  ///
  /// In az, this message translates to:
  /// **'Ləğv edilib'**
  String get devicesRevoked;

  /// No description provided for @devicesBoundAt.
  ///
  /// In az, this message translates to:
  /// **'Qoşulub: {date}'**
  String devicesBoundAt(String date);

  /// No description provided for @devicesRevoke.
  ///
  /// In az, this message translates to:
  /// **'Ayır'**
  String get devicesRevoke;

  /// No description provided for @devicesRevokeConfirm.
  ///
  /// In az, this message translates to:
  /// **'Bu cihaz ayrılsın? Həmin cihazda hesabdan çıxış ediləcək.'**
  String get devicesRevokeConfirm;

  /// No description provided for @devicesOnePolicy.
  ///
  /// In az, this message translates to:
  /// **'Hesab eyni anda yalnız bir cihazda aktiv ola bilər.'**
  String get devicesOnePolicy;

  /// No description provided for @securityTitle.
  ///
  /// In az, this message translates to:
  /// **'Təhlükəsizlik'**
  String get securityTitle;

  /// No description provided for @securityChangePassword.
  ///
  /// In az, this message translates to:
  /// **'Şifrəni dəyiş'**
  String get securityChangePassword;

  /// No description provided for @securityChangePasswordHint.
  ///
  /// In az, this message translates to:
  /// **'Bərpa kodu e-poçtunuza göndəriləcək.'**
  String get securityChangePasswordHint;

  /// No description provided for @securityRebind.
  ///
  /// In az, this message translates to:
  /// **'Bu cihazı yenidən təsdiqlə'**
  String get securityRebind;

  /// No description provided for @securityLocationNote.
  ///
  /// In az, this message translates to:
  /// **'QR kod yaradarkən məkanınız yoxlanılır. GPS yoxlaması dələduzluq riskini azaldır, lakin tam qoruma vermir; şübhəli cəhdlər qeydə alınır.'**
  String get securityLocationNote;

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

  /// No description provided for @profileVerification.
  ///
  /// In az, this message translates to:
  /// **'Təsdiqləmə'**
  String get profileVerification;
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
