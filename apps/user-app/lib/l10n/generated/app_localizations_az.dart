// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Azerbaijani (`az`).
class AppLocalizationsAz extends AppLocalizations {
  AppLocalizationsAz([String locale = 'az']) : super(locale);

  @override
  String get appName => 'Business Lunch';

  @override
  String get commonRetry => 'Yenidən cəhd et';

  @override
  String get commonCancel => 'Ləğv et';

  @override
  String get commonContinue => 'Davam et';

  @override
  String get commonSave => 'Yadda saxla';

  @override
  String get commonClose => 'Bağla';

  @override
  String get commonConfirm => 'Təsdiqlə';

  @override
  String get commonSeeAll => 'Hamısı';

  @override
  String get commonUnlimited => 'Limitsiz';

  @override
  String get commonOptional => 'İstəyə bağlı';

  @override
  String get commonApply => 'Tətbiq et';

  @override
  String get commonReset => 'Sıfırla';

  @override
  String get commonNext => 'Növbəti';

  @override
  String get commonSkip => 'Keç';

  @override
  String get commonOpenSettings => 'Ayarları aç';

  @override
  String get commonRefresh => 'Yenilə';

  @override
  String get commonLoadMore => 'Daha çox';

  @override
  String get commonNothingHere => 'Hələ heç nə yoxdur';

  @override
  String get navHome => 'Əsas';

  @override
  String get navDiscover => 'Restoranlar';

  @override
  String get navPlans => 'Abunəlik';

  @override
  String get navHistory => 'Tarixçə';

  @override
  String get navProfile => 'Profil';

  @override
  String get onboardingTitle1 => 'Hər iş günü nahar';

  @override
  String get onboardingBody1 => 'Bir abunəlik ilə tərəfdaş restoranlarda nahar edin.';

  @override
  String get onboardingTitle2 => 'Yaxınlıqdakı restoranlar';

  @override
  String get onboardingBody2 => 'Planınıza daxil olan menyuları xəritədə tapın.';

  @override
  String get onboardingTitle3 => 'QR kod ilə ödəniş';

  @override
  String get onboardingBody3 => 'Restoranda QR kodu göstərin — kassir onu skan edir.';

  @override
  String get onboardingStart => 'Başlayaq';

  @override
  String get loginTitle => 'Daxil olun';

  @override
  String get loginSubtitle => 'Hesabınıza daxil olun';

  @override
  String get loginIdentifierLabel => 'E-poçt və ya telefon';

  @override
  String get passwordLabel => 'Şifrə';

  @override
  String get loginButton => 'Daxil ol';

  @override
  String get loginForgot => 'Şifrəni unutmusunuz?';

  @override
  String get loginNoAccount => 'Hesabınız yoxdur?';

  @override
  String get loginCreateAccount => 'Qeydiyyatdan keçin';

  @override
  String get registerTitle => 'Qeydiyyat';

  @override
  String get registerTypePersonal => 'Şəxsi';

  @override
  String get registerTypeCorporate => 'Korporativ';

  @override
  String get registerCorporateHint => 'Şirkətinizin e-poçtunuza göndərdiyi dəvət kodunu daxil edin. Kod yalnız həmin e-poçt ilə işləyir.';

  @override
  String get fullNameLabel => 'Ad və soyad';

  @override
  String get phoneLabel => 'Telefon nömrəsi';

  @override
  String get phoneHint => '+994501234567';

  @override
  String get emailLabel => 'E-poçt';

  @override
  String get invitationCodeLabel => 'Dəvət kodu';

  @override
  String get passwordHint => 'Ən azı 10 simvol, hərf və rəqəm';

  @override
  String get confirmPasswordLabel => 'Şifrənin təkrarı';

  @override
  String get registerButton => 'Hesab yarat';

  @override
  String get registerHaveAccount => 'Artıq hesabınız var?';

  @override
  String get forgotTitle => 'Şifrənin bərpası';

  @override
  String get forgotBody => 'E-poçt və ya telefonunuzu daxil edin. Hesab mövcuddursa, bərpa kodu göndəriləcək.';

  @override
  String get forgotSend => 'Kodu göndər';

  @override
  String get forgotHaveCode => 'Kodum var';

  @override
  String get resetTitle => 'Yeni şifrə';

  @override
  String get resetCodeLabel => 'Bərpa kodu';

  @override
  String get newPasswordLabel => 'Yeni şifrə';

  @override
  String get resetButton => 'Şifrəni dəyiş';

  @override
  String get resetDone => 'Şifrə dəyişdirildi. Yeni şifrə ilə daxil olun.';

  @override
  String get verifyTitle => 'Təsdiqləmə';

  @override
  String get verifyEmail => 'E-poçtu təsdiqlə';

  @override
  String get verifyPhone => 'Telefonu təsdiqlə';

  @override
  String verifyCodeSent(String destination) {
    return 'Kod $destination ünvanına göndərildi';
  }

  @override
  String get verifyCodeLabel => '6 rəqəmli kod';

  @override
  String get verifySendCode => 'Kodu göndər';

  @override
  String get verified => 'Təsdiqlənib';

  @override
  String get notVerified => 'Təsdiqlənməyib';

  @override
  String get verifySuccess => 'Uğurla təsdiqləndi';

  @override
  String get validationRequired => 'Bu sahə məcburidir';

  @override
  String get validationEmail => 'Düzgün e-poçt daxil edin';

  @override
  String get validationPhone => 'Nömrəni beynəlxalq formatda daxil edin: +994…';

  @override
  String get validationPassword => 'Ən azı 10 simvol, hərf və rəqəm olmalıdır';

  @override
  String get validationPasswordMismatch => 'Şifrələr uyğun gəlmir';

  @override
  String get validationInvitationCode => 'Kod 10 simvoldan ibarətdir';

  @override
  String get validationCode => '6 rəqəmli kodu daxil edin';

  @override
  String get deviceTitle => 'Bu cihazı təsdiqləyin';

  @override
  String get deviceBody => 'Təhlükəsizlik üçün hesab yalnız bir cihazda aktiv ola bilər. Davam etsəniz, digər cihazlarda hesabdan çıxış ediləcək.';

  @override
  String get deviceWhy => 'Bu, QR kodların başqa telefondan istifadəsinin qarşısını alır.';

  @override
  String get deviceBindButton => 'Bu cihazı istifadə et';

  @override
  String get deviceSignOutInstead => 'Hesabdan çıx';

  @override
  String get noticeSessionRevoked => 'Hesabınız başqa cihazda aktivləşdirildi, buna görə bu cihazda çıxış edildi.';

  @override
  String get noticeSessionExpired => 'Sessiyanın müddəti bitdi. Yenidən daxil olun.';

  @override
  String get noticeAccountInactive => 'Hesabınız deaktiv edilib. Dəstək xidməti ilə əlaqə saxlayın.';

  @override
  String homeGreeting(String name) {
    return 'Salam, $name';
  }

  @override
  String get homeNoSubscriptionTitle => 'Aktiv abunəlik yoxdur';

  @override
  String get homeNoSubscriptionBody => 'Nahar etmək üçün plan seçin.';

  @override
  String get homeChoosePlan => 'Plan seç';

  @override
  String homeValidUntil(String date) {
    return '$date tarixinədək';
  }

  @override
  String get homeRemainingToday => 'Bu gün';

  @override
  String get homeRemainingMonth => 'Bu ay';

  @override
  String get homeRemainingTotal => 'Cəmi';

  @override
  String get homeLunchesLeft => 'Qalan naharlar';

  @override
  String get homeTodayAvailability => 'Bu günkü nahar';

  @override
  String homeServingNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count restoranda indi nahar var', zero: 'Hazırda planınıza daxil nahar verilmir');
    return '$_temp0';
  }

  @override
  String get homeNoLunchToday => 'Bu günkü limitiniz bitib';

  @override
  String get homeGetLunch => 'Nahar üçün QR';

  @override
  String get homeNearby => 'Yaxınlıqda';

  @override
  String get homeRecommended => 'Tövsiyə olunur';

  @override
  String get homeRecommendedHint => 'Planınıza daxil olan və indi nahar verən restoranlar';

  @override
  String get homeRecent => 'Son ziyarətlər';

  @override
  String get homePendingPayment => 'Ödəniş gözlənilir';

  @override
  String get homeLocationOff => 'Yaxınlıqdakı restoranları görmək üçün məkana icazə verin.';

  @override
  String get discoverTitle => 'Restoranlar';

  @override
  String get discoverSearchHint => 'Restoran adı';

  @override
  String get discoverList => 'Siyahı';

  @override
  String get discoverMap => 'Xəritə';

  @override
  String get discoverEligibleOnly => 'Planıma daxil olanlar';

  @override
  String get discoverAvailableNow => 'İndi nahar verir';

  @override
  String get discoverSort => 'Sıralama';

  @override
  String get discoverSortDistance => 'Məsafəyə görə';

  @override
  String get discoverSortName => 'Ada görə';

  @override
  String discoverRadius(String km) {
    return 'Radius: $km km';
  }

  @override
  String get discoverAreaNearMe => 'Yaxınlığımda';

  @override
  String get discoverAreaCity => 'Şəhər';

  @override
  String get discoverAreaMap => 'Xəritədə seçilmiş ərazi';

  @override
  String get discoverSearchThisArea => 'Bu ərazidə axtar';

  @override
  String get discoverCityHint => 'Məs. Bakı';

  @override
  String get discoverEmpty => 'Restoran tapılmadı';

  @override
  String get discoverEmptyBody => 'Filtrləri dəyişin və ya radiusu artırın.';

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
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Planınızda $count menyu', zero: 'Planınıza daxil menyu yoxdur');
    return '$_temp0';
  }

  @override
  String get servingNow => 'İndi nahar verir';

  @override
  String get notServingNow => 'İndi nahar vermir';

  @override
  String branchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count filial', one: '1 filial');
    return '$_temp0';
  }

  @override
  String lunchHours(String start, String end) {
    return 'Nahar: $start–$end';
  }

  @override
  String get restaurantBranches => 'Filiallar';

  @override
  String get branchOpeningHours => 'İş saatları';

  @override
  String get branchMenus => 'Nahar menyuları';

  @override
  String get branchNoMenus => 'Bu filialda hələ menyu yoxdur';

  @override
  String get branchNoLunch => 'Bu filial hazırda nahar vermir';

  @override
  String get menuIncluded => 'Planınıza daxildir';

  @override
  String get menuUpgradeRequired => 'Plan yüksəltməsi lazımdır';

  @override
  String get menuSubscriptionRequired => 'Abunəlik lazımdır';

  @override
  String get menuUnavailable => 'Hazırda mövcud deyil';

  @override
  String get reasonRestaurantInactive => 'Restoran müvəqqəti fəaliyyət göstərmir';

  @override
  String get reasonBranchInactive => 'Filial bağlıdır';

  @override
  String get reasonLunchNotOffered => 'Filial hazırda nahar vermir';

  @override
  String get reasonMenuInactive => 'Menyu deaktivdir';

  @override
  String get reasonNotYetValid => 'Menyu hələ başlamayıb';

  @override
  String get reasonExpired => 'Menyunun müddəti bitib';

  @override
  String get reasonNotServedToday => 'Bu gün verilmir';

  @override
  String get reasonOutsideHours => 'Nahar saatlarından kənar';

  @override
  String get menuItems => 'Menyuya daxildir';

  @override
  String get menuRegularPrice => 'Dəyəri';

  @override
  String menuServedOn(String days, String start, String end) {
    return 'Verilir: $days, $start–$end';
  }

  @override
  String get menuGetQr => 'Bu menyu üçün QR';

  @override
  String menuNotIncludedExplanation(String plan) {
    return 'Bu menyu \"$plan\" planınıza daxil deyil. Onu almaq üçün aşağıdakı planlardan birinə keçin.';
  }

  @override
  String get menuNoSubscriptionExplanation => 'Nahar almaq üçün bu menyunu daxil edən plana abunə olun.';

  @override
  String get menuUpgradeOptions => 'Bu menyunu daxil edən planlar';

  @override
  String get menuNoUpgradeOptions => 'Hazırda bu menyunu daxil edən satışda plan yoxdur.';

  @override
  String get menuSelect => 'Menyu seçin';

  @override
  String get weekdayShort1 => 'B.e';

  @override
  String get weekdayShort2 => 'Ç.a';

  @override
  String get weekdayShort3 => 'Ç';

  @override
  String get weekdayShort4 => 'C.a';

  @override
  String get weekdayShort5 => 'C';

  @override
  String get weekdayShort6 => 'Ş';

  @override
  String get weekdayShort7 => 'B';

  @override
  String get everyDay => 'Hər gün';

  @override
  String get qrTitle => 'Nahar QR kodu';

  @override
  String get qrLocating => 'Məkanınız müəyyən edilir…';

  @override
  String get qrGenerating => 'Təhlükəsiz kod yaradılır…';

  @override
  String get qrShowToStaff => 'Kodu kassirə göstərin';

  @override
  String qrExpiresIn(int seconds) {
    return '$seconds saniyə etibarlıdır';
  }

  @override
  String get qrExpired => 'Kodun müddəti bitdi';

  @override
  String get qrGenerateAgain => 'Yeni kod yarat';

  @override
  String get qrAutoRefreshed => 'Kod avtomatik yeniləndi';

  @override
  String get qrRefreshLimitReached => 'Kod avtomatik yenilənmir. Hazır olanda yeni kod yaradın.';

  @override
  String get qrScanned => 'Kassir təsdiqləyir…';

  @override
  String get qrRedeemedTitle => 'Nuş olsun!';

  @override
  String get qrRedeemedBody => 'Nahar qeydə alındı.';

  @override
  String get qrSecurityNote => 'Kod 30 saniyə etibarlıdır, yalnız bir dəfə istifadə olunur və yalnız bu filialda işləyir.';

  @override
  String get qrDone => 'Hazırdır';

  @override
  String get qrPreparing => 'Hazırlanır';

  @override
  String get locationDisabled => 'GPS söndürülüb. Məkan xidmətlərini aktiv edin.';

  @override
  String get locationDenied => 'Məkana icazə verilmədi. Nahar üçün restoranda olduğunuzu təsdiqləməliyik.';

  @override
  String get locationDeniedForever => 'Məkan icazəsi bağlıdır. Tətbiq ayarlarından icazə verin.';

  @override
  String get locationUnavailable => 'Məkan müəyyən edilə bilmədi. Açıq yerə keçib yenidən cəhd edin.';

  @override
  String get locationAccuracy => 'Məkan dəqiqliyi kifayət deyil. Bir az gözləyib yenidən cəhd edin.';

  @override
  String locationTooFar(String distance) {
    return 'Restorandan çox uzaqsınız ($distance). Filialın 200 metrliyində olmalısınız.';
  }

  @override
  String get locationMocked => 'Saxta məkan aşkarlandı. Məkan saxtalaşdırma tətbiqlərini söndürün.';

  @override
  String get locationStale => 'Məkan məlumatı köhnədir. Yenidən cəhd edin.';

  @override
  String get locationRejected => 'Məkanınız təsdiqlənmədi. Cihazın saatını və GPS-i yoxlayın.';

  @override
  String get errorNoInternet => 'İnternet bağlantısı yoxdur. Bağlantını yoxlayın.';

  @override
  String get errorTimeout => 'Server cavab vermir. Bir az sonra yenidən cəhd edin.';

  @override
  String get errorServer => 'Serverdə xəta baş verdi. Bir az sonra yenidən cəhd edin.';

  @override
  String get errorUnauthorized => 'Yenidən daxil olmalısınız.';

  @override
  String get errorForbidden => 'Bu əməliyyata icazəniz yoxdur.';

  @override
  String get errorNotFound => 'Məlumat tapılmadı.';

  @override
  String get errorConflict => 'Əməliyyat artıq icra olunub.';

  @override
  String get errorValidation => 'Daxil edilən məlumatları yoxlayın.';

  @override
  String get errorTooManyRequests => 'Çox sayda cəhd. Bir dəqiqə gözləyin.';

  @override
  String get errorUnknown => 'Gözlənilməz xəta baş verdi.';

  @override
  String get errorInvalidCredentials => 'E-poçt/telefon və ya şifrə yanlışdır.';

  @override
  String get errorAccountExists => 'Bu e-poçt və ya telefonla hesab artıq mövcuddur.';

  @override
  String get errorInvalidInvitation => 'Dəvət kodu yanlışdır, müddəti bitib və ya başqa e-poçt üçündür.';

  @override
  String get errorCompanyInactive => 'Şirkət hesabı aktiv deyil.';

  @override
  String get errorAlreadyMember => 'Siz artıq şirkət üzvüsünüz.';

  @override
  String get errorDeviceNotVerified => 'Bu cihaz hesabınız üçün təsdiqlənməyib. Cihazı yenidən təsdiqləyin.';

  @override
  String get errorReauthFailed => 'Şifrə yanlışdır.';

  @override
  String get errorNoActiveSubscription => 'Aktiv abunəliyiniz yoxdur və ya müddəti bitib.';

  @override
  String get errorMenuNotInPlan => 'Bu menyu abunəliyinizə daxil deyil.';

  @override
  String get errorMenuNotAtBranch => 'Bu menyu seçilmiş filialda verilmir.';

  @override
  String get errorLunchNotAvailable => 'Bu nahar hazırda mövcud deyil.';

  @override
  String get errorDailyLimit => 'Bu günkü nahar limitiniz bitib.';

  @override
  String get errorMonthlyLimit => 'Bu ayın nahar limiti bitib.';

  @override
  String get errorTotalLimit => 'Abunəliyin bütün naharlarından istifadə edilib.';

  @override
  String get errorQrExpired => 'QR kodun müddəti bitib. Yeni kod yaradın.';

  @override
  String get errorSubscriptionActive => 'Artıq aktiv abunəliyiniz var.';

  @override
  String get errorPlanNotAvailable => 'Bu plan hazırda satışda deyil.';

  @override
  String get errorCompanyBilling => 'Şirkətinizin ödəniş hesabı hələ hazır deyil. Şirkət administratoru ilə əlaqə saxlayın.';

  @override
  String get errorInvalidResetToken => 'Bərpa kodu yanlışdır və ya müddəti bitib.';

  @override
  String get errorInvalidVerificationCode => 'Kod yanlışdır və ya müddəti bitib.';

  @override
  String get errorAlreadyVerified => 'Artıq təsdiqlənib.';

  @override
  String get errorTooManyCodes => 'Çox sayda kod istənilib. Sonra yenidən cəhd edin.';

  @override
  String get errorPaymentProvider => 'Ödəniş xidməti əlçatan deyil. Pul tutulmayıb, yenidən cəhd edin.';

  @override
  String get errorNoPendingPurchase => 'Ödəniş gözləyən alış yoxdur.';

  @override
  String get errorEmailLocked => 'Şirkət üzvləri e-poçtu dəyişə bilməz.';

  @override
  String get promoNotFound => 'Belə promo kod yoxdur.';

  @override
  String get promoInactive => 'Promo kod aktiv deyil.';

  @override
  String get promoNotStarted => 'Promo kod hələ qüvvədə deyil.';

  @override
  String get promoExpired => 'Promo kodun müddəti bitib.';

  @override
  String get promoNotApplicable => 'Promo kod bu plana aid deyil.';

  @override
  String get promoCurrency => 'Promo kod bu valyutaya aid deyil.';

  @override
  String get promoMinPurchase => 'Plan qiyməti minimum məbləğdən aşağıdır.';

  @override
  String get promoUsageLimit => 'Promo kodun limiti bitib.';

  @override
  String get promoUserLimit => 'Bu promo koddan artıq istifadə etmisiniz.';

  @override
  String get plansTitle => 'Abunəlik';

  @override
  String get plansMySubscription => 'Mənim abunəliyim';

  @override
  String get plansAvailable => 'Planlar';

  @override
  String get plansCompare => 'Müqayisə et';

  @override
  String get plansCompareHint => 'Müqayisə üçün ən azı iki plan seçin';

  @override
  String plansDuration(int months) {
    String _temp0 = intl.Intl.pluralLogic(months, locale: localeName, other: '$months ay', one: '1 ay');
    return '$_temp0';
  }

  @override
  String get plansLimitDaily => 'Gündəlik';

  @override
  String get plansLimitMonthly => 'Aylıq';

  @override
  String get plansLimitTotal => 'Cəmi';

  @override
  String get plansLunchLimits => 'Nahar limitləri';

  @override
  String plansMenuCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count menyu', one: '1 menyu');
    return '$_temp0';
  }

  @override
  String get plansIncludedMenus => 'Daxil olan restoranlar və menyular';

  @override
  String get plansBuy => 'Bu planı al';

  @override
  String get plansEmpty => 'Hazırda satışda plan yoxdur';

  @override
  String get plansPrice => 'Qiymət';

  @override
  String get plansDurationLabel => 'Müddət';

  @override
  String get plansRestaurants => 'Restoranlar';

  @override
  String get plansCurrent => 'Cari plan';

  @override
  String get checkoutTitle => 'Alışın təsdiqi';

  @override
  String get checkoutPromoLabel => 'Promo kod';

  @override
  String get checkoutApplyPromo => 'Tətbiq et';

  @override
  String get checkoutPromoApplied => 'Promo kod tətbiq olundu';

  @override
  String get checkoutListPrice => 'Plan qiyməti';

  @override
  String get checkoutDiscount => 'Endirim';

  @override
  String get checkoutTotal => 'Cəmi';

  @override
  String get checkoutYouPay => 'Siz ödəyirsiniz';

  @override
  String get checkoutCompanyPays => 'Şirkət ödəyir';

  @override
  String get checkoutConfirm => 'Ödənişə keç';

  @override
  String get checkoutConfirmFree => 'Aktivləşdir';

  @override
  String get checkoutNote => 'Abunəlik yalnız ödəniş provayderi ödənişi təsdiqlədikdən sonra aktivləşir.';

  @override
  String get checkoutReplacesPending => 'Ödəniş gözləyən əvvəlki alış ləğv ediləcək.';

  @override
  String get paymentTitle => 'Ödəniş';

  @override
  String get paymentPending => 'Ödəniş gözlənilir';

  @override
  String get paymentPendingBody => 'Ödənişi ödəniş səhifəsində tamamlayın. Status avtomatik yenilənəcək.';

  @override
  String get paymentAwaitingProvider => 'Ödəniş provayderinin təsdiqi gözlənilir.';

  @override
  String get paymentSucceeded => 'Ödəniş təsdiqləndi';

  @override
  String get paymentSucceededBody => 'Abunəliyiniz aktivdir. Nuş olsun!';

  @override
  String get paymentFailed => 'Ödəniş uğursuz oldu';

  @override
  String get paymentFailedBody => 'Pul tutulmayıb. Yenidən cəhd edə bilərsiniz.';

  @override
  String get paymentCancelled => 'Ödəniş ləğv edildi';

  @override
  String get paymentOpenCheckout => 'Ödəniş səhifəsini aç';

  @override
  String get paymentCheckoutFailed => 'Ödəniş səhifəsi açıla bilmədi.';

  @override
  String get paymentCancel => 'Alışı ləğv et';

  @override
  String get paymentCancelConfirm => 'Alış ləğv edilsin? Ödəniş edilməyəcək.';

  @override
  String get paymentSandbox => 'Test ödənişi (yalnız inkişaf mühiti)';

  @override
  String get paymentSandboxApprove => 'Ödənişi təsdiqlə';

  @override
  String get paymentSandboxDecline => 'Rədd et';

  @override
  String get paymentToHome => 'Əsas səhifəyə';

  @override
  String get paymentTryAgain => 'Yenidən al';

  @override
  String get subscriptionStatusACTIVE => 'Aktiv';

  @override
  String get subscriptionStatusPENDING_PAYMENT => 'Ödəniş gözlənilir';

  @override
  String get subscriptionStatusEXPIRED => 'Müddəti bitib';

  @override
  String get subscriptionStatusCANCELLED => 'Ləğv edilib';

  @override
  String get subscriptionStatusSUSPENDED => 'Dayandırılıb';

  @override
  String get subscriptionHistory => 'Abunəlik tarixçəsi';

  @override
  String subscriptionPeriod(String from, String to) {
    return '$from – $to';
  }

  @override
  String get subscriptionYouPaid => 'Ödədiyiniz';

  @override
  String get subscriptionCompanyShare => 'Şirkətin payı';

  @override
  String get subscriptionNone => 'Hələ abunəlik yoxdur';

  @override
  String subscriptionExpiredNotice(String plan) {
    return '\"$plan\" abunəliyinizin müddəti bitib. Davam etmək üçün yeni plan seçin.';
  }

  @override
  String get historyTitle => 'Nahar tarixçəsi';

  @override
  String get historyEmpty => 'Hələ nahar etməmisiniz';

  @override
  String get historyDates => 'Tarix aralığı';

  @override
  String get historyRestaurant => 'Restoran';

  @override
  String get historyAllRestaurants => 'Bütün restoranlar';

  @override
  String get historyCompleted => 'Tamamlandı';

  @override
  String get historyCancelled => 'Ləğv edildi';

  @override
  String historyReference(String reference) {
    return 'Ref: $reference';
  }

  @override
  String get profileTitle => 'Profil';

  @override
  String get profilePersonal => 'Şəxsi məlumatlar';

  @override
  String get profileAccountType => 'Hesab növü';

  @override
  String get accountTypeB2C => 'Şəxsi';

  @override
  String get accountTypeB2B => 'Korporativ';

  @override
  String get profileCompany => 'Şirkət';

  @override
  String get profilePaymentShare => 'Ödəniş bölgüsü';

  @override
  String get allocationUSER_PAYS_100 => '100% işçi';

  @override
  String get allocationSPLIT_50_50 => '50% işçi / 50% şirkət';

  @override
  String get allocationCOMPANY_PAYS_100 => '100% şirkət';

  @override
  String get allocationDefault => 'Şirkətin standart qaydası';

  @override
  String get profileJoinCompany => 'Şirkətə qoşul';

  @override
  String get profileJoinCompanyHint => 'Şirkətinizin e-poçtunuza göndərdiyi dəvət kodunu daxil edin.';

  @override
  String get profileJoined => 'Şirkətə qoşuldunuz';

  @override
  String get profileSubscription => 'Abunəlik';

  @override
  String get profileDevices => 'Cihazlar';

  @override
  String get profileSecurity => 'Təhlükəsizlik';

  @override
  String get profileLanguage => 'Dil';

  @override
  String get profileLogout => 'Hesabdan çıx';

  @override
  String get profileLogoutConfirm => 'Hesabdan çıxmaq istəyirsiniz?';

  @override
  String get profileEdit => 'Redaktə et';

  @override
  String get profileSaved => 'Yadda saxlanıldı';

  @override
  String get profileContactChangeNote => 'E-poçt və ya telefon dəyişsə, onu yenidən təsdiqləməlisiniz.';

  @override
  String get devicesTitle => 'Cihazlar';

  @override
  String get devicesThis => 'Bu cihaz';

  @override
  String get devicesActive => 'Aktiv';

  @override
  String get devicesRevoked => 'Ləğv edilib';

  @override
  String devicesBoundAt(String date) {
    return 'Qoşulub: $date';
  }

  @override
  String get devicesRevoke => 'Ayır';

  @override
  String get devicesRevokeConfirm => 'Bu cihaz ayrılsın? Həmin cihazda hesabdan çıxış ediləcək.';

  @override
  String get devicesOnePolicy => 'Hesab eyni anda yalnız bir cihazda aktiv ola bilər.';

  @override
  String get securityTitle => 'Təhlükəsizlik';

  @override
  String get securityChangePassword => 'Şifrəni dəyiş';

  @override
  String get securityChangePasswordHint => 'Bərpa kodu e-poçtunuza göndəriləcək.';

  @override
  String get securityRebind => 'Bu cihazı yenidən təsdiqlə';

  @override
  String get securityLocationNote =>
      'QR kod yaradarkən məkanınız yoxlanılır. GPS yoxlaması dələduzluq riskini azaldır, lakin tam qoruma vermir; şübhəli cəhdlər qeydə alınır.';

  @override
  String get languageAz => 'Azərbaycan dili';

  @override
  String get languageEn => 'English';

  @override
  String get languageRu => 'Русский';

  @override
  String get profileVerification => 'Təsdiqləmə';
}
