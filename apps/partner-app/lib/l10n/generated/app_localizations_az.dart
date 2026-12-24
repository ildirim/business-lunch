// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Azerbaijani (`az`).
class AppLocalizationsAz extends AppLocalizations {
  AppLocalizationsAz([String locale = 'az']) : super(locale);

  @override
  String get appName => 'Business Lunch Partner';

  @override
  String get commonRetry => 'Yenidən cəhd et';

  @override
  String get commonCancel => 'Ləğv et';

  @override
  String get commonConfirm => 'Təsdiqlə';

  @override
  String get commonClose => 'Bağla';

  @override
  String get commonApply => 'Tətbiq et';

  @override
  String get commonLoadMore => 'Daha çox';

  @override
  String get commonOpenSettings => 'Ayarları aç';

  @override
  String get commonRefresh => 'Yenilə';

  @override
  String get commonAll => 'Hamısı';

  @override
  String get commonUnlimited => 'Limitsiz';

  @override
  String get commonSeeAll => 'Hamısı';

  @override
  String get commonNothing => 'Hələ heç nə yoxdur';

  @override
  String get navHome => 'Əsas';

  @override
  String get navScan => 'Skan';

  @override
  String get navHistory => 'Tarixçə';

  @override
  String get navStatistics => 'Statistika';

  @override
  String get navMore => 'Digər';

  @override
  String get loginTitle => 'Tərəfdaş girişi';

  @override
  String get loginSubtitle => 'Restoran əməkdaşları üçün';

  @override
  String get loginIdentifierLabel => 'Telefon və ya e-poçt';

  @override
  String get passwordLabel => 'Şifrə';

  @override
  String get loginButton => 'Daxil ol';

  @override
  String get loginForgot => 'Şifrəni unutmusunuz?';

  @override
  String get loginDeviceNote => 'Skanlar yalnız daxil olduğunuz cihazdan qəbul edilir.';

  @override
  String get forgotTitle => 'Şifrənin bərpası';

  @override
  String get forgotBody => 'Telefon və ya e-poçtunuzu daxil edin. Hesab mövcuddursa, bərpa kodu göndəriləcək.';

  @override
  String get forgotSend => 'Kodu göndər';

  @override
  String get forgotHaveCode => 'Kodum var';

  @override
  String get resetTitle => 'Yeni şifrə';

  @override
  String get resetCodeLabel => 'Bərpa kodu';

  @override
  String get resetButton => 'Şifrəni dəyiş';

  @override
  String get resetDone => 'Şifrə dəyişdirildi. Yeni şifrə ilə daxil olun.';

  @override
  String get validationRequired => 'Bu sahə məcburidir';

  @override
  String get validationPassword => 'Ən azı 10 simvol, hərf və rəqəm olmalıdır';

  @override
  String get noticeSessionRevoked => 'Sessiyanız bağlandı. Yenidən daxil olun.';

  @override
  String get noticeSessionExpired => 'Sessiyanın müddəti bitdi. Yenidən daxil olun.';

  @override
  String get noticeAccountInactive => 'Hesabınız deaktiv edilib. Restoran rəhbərliyi ilə əlaqə saxlayın.';

  @override
  String get branchSelectTitle => 'Filial seçin';

  @override
  String get branchSelectBody => 'Skanlar seçdiyiniz filial üçün yoxlanılır. Yalnız sizə təyin olunmuş filiallar göstərilir.';

  @override
  String get branchCurrent => 'Cari filial';

  @override
  String get branchChange => 'Filialı dəyiş';

  @override
  String get branchNoneAssigned => 'Sizə heç bir filial təyin olunmayıb.';

  @override
  String get branchLunchOn => 'Nahar xidməti aktivdir';

  @override
  String get branchLunchOff => 'Nahar xidməti dayandırılıb';

  @override
  String branchLunchHours(String start, String end) {
    return 'Nahar: $start–$end';
  }

  @override
  String get branchOpeningHours => 'İş saatları';

  @override
  String get branchAddress => 'Ünvan';

  @override
  String get branchPhone => 'Telefon';

  @override
  String get branchToggleLunch => 'Nahar xidməti';

  @override
  String get branchToggleHint => 'Söndürüldükdə bu filialda QR kodlar qəbul edilmir.';

  @override
  String get branchPauseConfirm => 'Bu filialda nahar xidməti dayandırılsın?';

  @override
  String get branchClosed => 'Bağlı';

  @override
  String get branchesTitle => 'Filiallar';

  @override
  String get menusTitle => 'Nahar menyuları';

  @override
  String get menusEmpty => 'Bu filialda menyu yoxdur';

  @override
  String get menuAvailableNow => 'İndi verilir';

  @override
  String get menuNotAvailable => 'İndi verilmir';

  @override
  String get menuReadOnlyNote => 'Menyu, qiymət və plan uyğunluğu platforma administratoru tərəfindən idarə olunur.';

  @override
  String menuServed(String days, String start, String end) {
    return '$days, $start–$end';
  }

  @override
  String get menuStatusDRAFT => 'Qaralama';

  @override
  String get menuStatusINACTIVE => 'Deaktiv';

  @override
  String get menuStatusACTIVE => 'Aktiv';

  @override
  String get everyDay => 'Hər gün';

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
  String get reasonRESTAURANT_INACTIVE => 'Restoran deaktivdir';

  @override
  String get reasonBRANCH_INACTIVE => 'Filial deaktivdir';

  @override
  String get reasonLUNCH_NOT_OFFERED => 'Nahar xidməti dayandırılıb';

  @override
  String get reasonMENU_INACTIVE => 'Menyu aktiv deyil';

  @override
  String get reasonMENU_NOT_YET_VALID => 'Menyu hələ başlamayıb';

  @override
  String get reasonMENU_EXPIRED => 'Menyunun müddəti bitib';

  @override
  String get reasonNOT_SERVED_TODAY => 'Bu gün verilmir';

  @override
  String get reasonOUTSIDE_SERVING_HOURS => 'Nahar saatlarından kənar';

  @override
  String homeGreeting(String name) {
    return 'Salam, $name';
  }

  @override
  String get homeToday => 'Bu gün';

  @override
  String get homeRedemptions => 'Naharlar';

  @override
  String get homeSuccessfulScans => 'Uğurlu skan';

  @override
  String get homeFailedScans => 'Uğursuz skan';

  @override
  String get homePending => 'Təsdiq gözləyir';

  @override
  String get homePayout => 'Təxmini ödəniş';

  @override
  String get homeRecent => 'Son əməliyyatlar';

  @override
  String get homeScanCta => 'QR kodu skan et';

  @override
  String get homeNoActivity => 'Bu gün hələ nahar verilməyib';

  @override
  String get roleOWNER => 'Sahibkar';

  @override
  String get roleMANAGER => 'Menecer';

  @override
  String get roleCASHIER => 'Kassir';

  @override
  String get scanTitle => 'QR kodu skan edin';

  @override
  String get scanGuidance => 'Müştərinin QR kodunu çərçivəyə yerləşdirin';

  @override
  String scanBranch(String branch) {
    return 'Filial: $branch';
  }

  @override
  String get scanVerifying => 'Server yoxlayır…';

  @override
  String get scanLocating => 'Məkan yoxlanılır…';

  @override
  String get scanConfirming => 'Nahar qeydə alınır…';

  @override
  String get scanVerifiedTitle => 'QR kod təsdiqləndi';

  @override
  String get scanVerifiedHint => 'Düzgün yeməyi verdiyinizə əmin olun, sonra təsdiqləyin.';

  @override
  String get scanCustomer => 'Müştəri';

  @override
  String get scanPlan => 'Abunəlik';

  @override
  String get scanRestaurant => 'Restoran';

  @override
  String get scanBranchLabel => 'Filial';

  @override
  String get scanMenu => 'Nahar menyusu';

  @override
  String get scanItems => 'Tərkibi';

  @override
  String get scanRemainingToday => 'Bu gün qalan';

  @override
  String scanValidFor(int seconds) {
    return 'Təsdiq üçün $seconds san.';
  }

  @override
  String get scanConfirmLunch => 'Naharı təsdiqlə';

  @override
  String get scanCancel => 'Ləğv et';

  @override
  String get scanRedeemedTitle => 'Nahar qeydə alındı';

  @override
  String scanReference(String reference) {
    return 'Ref: $reference';
  }

  @override
  String get scanNext => 'Növbəti müştəri';

  @override
  String get scanFailedTitle => 'Qəbul edilmədi';

  @override
  String get scanVerificationExpired => 'Təsdiq müddəti bitdi. Kodu yenidən skan edin.';

  @override
  String get scanNotOurCode => 'Bu Business Lunch QR kodu deyil.';

  @override
  String get scanCameraDenied => 'Kameraya icazə verilməyib. Skan üçün ayarlardan icazə verin.';

  @override
  String get scanCameraUnavailable => 'Kamera işə salına bilmədi.';

  @override
  String get scanTorch => 'Fənər';

  @override
  String get scanSwitchCamera => 'Kameranı dəyiş';

  @override
  String get scanNoBranch => 'Skan etmək üçün əvvəlcə filial seçin.';

  @override
  String get errQR_EXPIRED => 'QR kodun müddəti bitib. Müştəridən yeni kod yaratmasını xahiş edin.';

  @override
  String get errQR_ALREADY_USED => 'Bu QR kod artıq istifadə olunub.';

  @override
  String get errQR_ALREADY_SCANNED => 'Bu QR kod artıq başqa əməkdaş tərəfindən skan edilib.';

  @override
  String get errQR_INVALID => 'Etibarsız QR kod.';

  @override
  String get errQR_REVOKED => 'Bu kod əvəz olunub. Müştəridən yeni kodu göstərməsini xahiş edin.';

  @override
  String get errQR_FAILED => 'Bu QR kod artıq istifadə edilə bilməz.';

  @override
  String get errQR_BRANCH_MISMATCH => 'Bu kod başqa filial üçün yaradılıb.';

  @override
  String get errSUBSCRIPTION_NOT_ACTIVE => 'Müştərinin abunəliyi aktiv deyil və ya müddəti bitib.';

  @override
  String get errMENU_NOT_IN_PLAN => 'Bu menyu müştərinin planına daxil deyil.';

  @override
  String get errBRANCH_NOT_AUTHORIZED => 'Bu filialda nahar qeydə almağa icazəniz yoxdur.';

  @override
  String get errSCANNER_DEVICE_NOT_AUTHORIZED => 'Skan yalnız daxil olduğunuz cihazdan edilə bilər. Yenidən daxil olun.';

  @override
  String get errSTAFF_ACCESS_DISABLED => 'Əməkdaş girişi deaktiv edilib.';

  @override
  String errLOCATION_OUT_OF_RANGE(String distance) {
    return 'Bu cihaz filialdan çox uzaqdadır ($distance).';
  }

  @override
  String get errLOCATION_MOCKED => 'Saxta məkan aşkarlandı.';

  @override
  String get errLOCATION_ACCURACY => 'Məkan dəqiqliyi kifayət deyil. Yenidən cəhd edin.';

  @override
  String get errLOCATION_STALE => 'Məkan məlumatı köhnədir. Yenidən cəhd edin.';

  @override
  String get errLOCATION_REJECTED => 'Məkan təsdiqlənmədi. Cihazın saatını və GPS-i yoxlayın.';

  @override
  String get errDAILY_LIMIT_REACHED => 'Müştərinin bu günkü nahar limiti bitib.';

  @override
  String get errMONTHLY_LIMIT_REACHED => 'Müştərinin aylıq nahar limiti bitib.';

  @override
  String get errTOTAL_LIMIT_REACHED => 'Müştərinin abunəliyindəki bütün naharlar istifadə olunub.';

  @override
  String get errLUNCH_NOT_AVAILABLE => 'Bu nahar hazırda mövcud deyil.';

  @override
  String get errCUSTOMER_INACTIVE => 'Müştərinin hesabı aktiv deyil.';

  @override
  String get errINVALID_VERIFICATION => 'Bu təsdiq sizin sessiyanız üçün etibarlı deyil. Kodu yenidən skan edin.';

  @override
  String get errREDEMPTION_IN_PROGRESS => 'Əməliyyat hələ icra olunur. Bir an gözləyin.';

  @override
  String get errINVALID_CREDENTIALS => 'Telefon/e-poçt və ya şifrə yanlışdır.';

  @override
  String get errINVALID_RESET_TOKEN => 'Bərpa kodu yanlışdır və ya müddəti bitib.';

  @override
  String get errMISSING_PERMISSION => 'Bu əməliyyata icazəniz yoxdur.';

  @override
  String get errNoInternet => 'İnternet bağlantısı yoxdur. Bağlantını yoxlayın.';

  @override
  String get errTimeout => 'Server cavab vermir. Yenidən cəhd edin.';

  @override
  String get errServer => 'Serverdə xəta baş verdi. Bir az sonra yenidən cəhd edin.';

  @override
  String get errUnauthorized => 'Yenidən daxil olmalısınız.';

  @override
  String get errForbidden => 'Bu əməliyyata icazəniz yoxdur.';

  @override
  String get errNotFound => 'Məlumat tapılmadı.';

  @override
  String get errConflict => 'Əməliyyat artıq icra olunub.';

  @override
  String get errValidation => 'Məlumatları yoxlayın.';

  @override
  String get errTooManyRequests => 'Çox sayda cəhd. Bir dəqiqə gözləyin.';

  @override
  String get errUnknown => 'Gözlənilməz xəta baş verdi.';

  @override
  String get locationDisabled => 'GPS söndürülüb. Məkan xidmətlərini aktiv edin.';

  @override
  String get locationDenied => 'Məkana icazə verilməyib. Skan üçün filialda olduğunuzu təsdiqləməliyik.';

  @override
  String get locationDeniedForever => 'Məkan icazəsi bağlıdır. Tətbiq ayarlarından icazə verin.';

  @override
  String get locationUnavailable => 'Məkan müəyyən edilə bilmədi. Yenidən cəhd edin.';

  @override
  String get locationAccuracy => 'Məkan dəqiqliyi kifayət deyil. Bir az gözləyin.';

  @override
  String distanceMeters(String meters) {
    return '$meters m';
  }

  @override
  String distanceKm(String km) {
    return '$km km';
  }

  @override
  String get historyTitle => 'Əməliyyat tarixçəsi';

  @override
  String get historyEmpty => 'Seçilmiş dövrdə nahar yoxdur';

  @override
  String get historyToday => 'Bu gün';

  @override
  String get historyYesterday => 'Dünən';

  @override
  String get historyLast7 => 'Son 7 gün';

  @override
  String get historyLast30 => 'Son 30 gün';

  @override
  String get historyCustom => 'Tarix seç';

  @override
  String get historyMenu => 'Menyu';

  @override
  String get historyAllMenus => 'Bütün menyular';

  @override
  String get historyStatus => 'Status';

  @override
  String get historyCompleted => 'Tamamlandı';

  @override
  String get historyCancelled => 'Ləğv edildi';

  @override
  String historyStaff(String name) {
    return 'Əməkdaş: $name';
  }

  @override
  String historyPayout(String amount) {
    return 'Ödəniş: $amount';
  }

  @override
  String get statsTitle => 'Statistika';

  @override
  String get statsToday => 'Bu gün';

  @override
  String get statsWeek => 'Son 7 gün';

  @override
  String get statsMonth => 'Bu ay';

  @override
  String get statsRedemptions => 'Naharlar';

  @override
  String get statsPayout => 'Təxmini ödəniş';

  @override
  String get statsFailed => 'Uğursuz yoxlamalar';

  @override
  String get statsDaily => 'Gündəlik naharlar (30 gün)';

  @override
  String get statsTopMenus => 'Ən populyar menyular (bu ay)';

  @override
  String get statsFailureReasons => 'Uğursuzluq səbəbləri (30 gün)';

  @override
  String get statsNoData => 'Məlumat yoxdur';

  @override
  String get statsRestricted => 'Statistika yalnız sahibkar və menecerlər üçündür.';

  @override
  String get staffTitle => 'Əməkdaşlar';

  @override
  String get staffEmpty => 'Əməkdaş tapılmadı';

  @override
  String get staffBranches => 'Filiallar';

  @override
  String staffLastLogin(String date) {
    return 'Son giriş: $date';
  }

  @override
  String get staffNeverLoggedIn => 'Hələ daxil olmayıb';

  @override
  String get staffStatusACTIVE => 'Aktiv';

  @override
  String get staffStatusSUSPENDED => 'Dayandırılıb';

  @override
  String get staffStatusDISABLED => 'Deaktiv';

  @override
  String get staffReadOnlyNote => 'Əməkdaşların əlavə edilməsi və dəyişdirilməsi platforma administratoru tərəfindən edilir.';

  @override
  String get staffSearch => 'Ad və ya telefon';

  @override
  String get notificationsTitle => 'Bildirişlər';

  @override
  String get notificationsEmpty => 'Bildiriş yoxdur';

  @override
  String get moreTitle => 'Digər';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileRole => 'Vəzifə';

  @override
  String get profileRestaurant => 'Restoran';

  @override
  String get profileLanguage => 'Dil';

  @override
  String get profileLogout => 'Hesabdan çıx';

  @override
  String get profileLogoutConfirm => 'Hesabdan çıxmaq istəyirsiniz?';

  @override
  String get languageAz => 'Azərbaycan dili';

  @override
  String get languageEn => 'English';

  @override
  String get languageRu => 'Русский';
}
