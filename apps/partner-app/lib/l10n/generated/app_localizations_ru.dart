// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Business Lunch Partner';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonConfirm => 'Подтвердить';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get commonApply => 'Применить';

  @override
  String get commonLoadMore => 'Загрузить ещё';

  @override
  String get commonOpenSettings => 'Открыть настройки';

  @override
  String get commonRefresh => 'Обновить';

  @override
  String get commonAll => 'Все';

  @override
  String get commonUnlimited => 'Без ограничений';

  @override
  String get commonSeeAll => 'Все';

  @override
  String get commonNothing => 'Пока ничего нет';

  @override
  String get navHome => 'Главная';

  @override
  String get navScan => 'Скан';

  @override
  String get navHistory => 'История';

  @override
  String get navStatistics => 'Статистика';

  @override
  String get navMore => 'Ещё';

  @override
  String get loginTitle => 'Вход для партнёров';

  @override
  String get loginSubtitle => 'Для сотрудников ресторана';

  @override
  String get loginIdentifierLabel => 'Телефон или эл. почта';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get loginButton => 'Войти';

  @override
  String get loginForgot => 'Забыли пароль?';

  @override
  String get loginDeviceNote => 'Сканирование принимается только с устройства, на котором вы вошли.';

  @override
  String get forgotTitle => 'Восстановление пароля';

  @override
  String get forgotBody => 'Введите телефон или почту. Если аккаунт существует, мы отправим код.';

  @override
  String get forgotSend => 'Отправить код';

  @override
  String get forgotHaveCode => 'У меня есть код';

  @override
  String get resetTitle => 'Новый пароль';

  @override
  String get resetCodeLabel => 'Код восстановления';

  @override
  String get resetButton => 'Сменить пароль';

  @override
  String get resetDone => 'Пароль изменён. Войдите с новым паролем.';

  @override
  String get validationRequired => 'Обязательное поле';

  @override
  String get validationPassword => 'Не менее 10 символов, буквы и цифры';

  @override
  String get noticeSessionRevoked => 'Сессия завершена. Войдите снова.';

  @override
  String get noticeSessionExpired => 'Сессия истекла. Войдите снова.';

  @override
  String get noticeAccountInactive => 'Ваш аккаунт деактивирован. Обратитесь к руководству ресторана.';

  @override
  String get branchSelectTitle => 'Выберите филиал';

  @override
  String get branchSelectBody => 'Скан проверяется для выбранного филиала. Показаны только назначенные вам филиалы.';

  @override
  String get branchCurrent => 'Текущий филиал';

  @override
  String get branchChange => 'Сменить филиал';

  @override
  String get branchNoneAssigned => 'Вам не назначены филиалы.';

  @override
  String get branchLunchOn => 'Обеды подаются';

  @override
  String get branchLunchOff => 'Обеды приостановлены';

  @override
  String branchLunchHours(String start, String end) {
    return 'Обед: $start–$end';
  }

  @override
  String get branchOpeningHours => 'Часы работы';

  @override
  String get branchAddress => 'Адрес';

  @override
  String get branchPhone => 'Телефон';

  @override
  String get branchToggleLunch => 'Обеды';

  @override
  String get branchToggleHint => 'Пока выключено, QR-коды в этом филиале не принимаются.';

  @override
  String get branchPauseConfirm => 'Приостановить обеды в этом филиале?';

  @override
  String get branchClosed => 'Закрыто';

  @override
  String get branchesTitle => 'Филиалы';

  @override
  String get menusTitle => 'Обеденные меню';

  @override
  String get menusEmpty => 'В этом филиале нет меню';

  @override
  String get menuAvailableNow => 'Подаётся сейчас';

  @override
  String get menuNotAvailable => 'Сейчас не подаётся';

  @override
  String get menuReadOnlyNote => 'Меню, цены и доступность в планах управляются администраторами платформы.';

  @override
  String menuServed(String days, String start, String end) {
    return '$days, $start–$end';
  }

  @override
  String get menuStatusDRAFT => 'Черновик';

  @override
  String get menuStatusINACTIVE => 'Неактивно';

  @override
  String get menuStatusACTIVE => 'Активно';

  @override
  String get everyDay => 'Каждый день';

  @override
  String get weekdayShort1 => 'Пн';

  @override
  String get weekdayShort2 => 'Вт';

  @override
  String get weekdayShort3 => 'Ср';

  @override
  String get weekdayShort4 => 'Чт';

  @override
  String get weekdayShort5 => 'Пт';

  @override
  String get weekdayShort6 => 'Сб';

  @override
  String get weekdayShort7 => 'Вс';

  @override
  String get reasonRESTAURANT_INACTIVE => 'Ресторан неактивен';

  @override
  String get reasonBRANCH_INACTIVE => 'Филиал неактивен';

  @override
  String get reasonLUNCH_NOT_OFFERED => 'Обеды приостановлены';

  @override
  String get reasonMENU_INACTIVE => 'Меню неактивно';

  @override
  String get reasonMENU_NOT_YET_VALID => 'Меню ещё не действует';

  @override
  String get reasonMENU_EXPIRED => 'Срок меню истёк';

  @override
  String get reasonNOT_SERVED_TODAY => 'Сегодня не подаётся';

  @override
  String get reasonOUTSIDE_SERVING_HOURS => 'Вне обеденных часов';

  @override
  String homeGreeting(String name) {
    return 'Здравствуйте, $name';
  }

  @override
  String get homeToday => 'Сегодня';

  @override
  String get homeRedemptions => 'Выдано обедов';

  @override
  String get homeSuccessfulScans => 'Успешные сканы';

  @override
  String get homeFailedScans => 'Неудачные сканы';

  @override
  String get homePending => 'Ждут подтверждения';

  @override
  String get homePayout => 'Ожидаемая выплата';

  @override
  String get homeRecent => 'Последние операции';

  @override
  String get homeScanCta => 'Сканировать QR-код';

  @override
  String get homeNoActivity => 'Сегодня обедов ещё не было';

  @override
  String get roleOWNER => 'Владелец';

  @override
  String get roleMANAGER => 'Менеджер';

  @override
  String get roleCASHIER => 'Кассир';

  @override
  String get scanTitle => 'Сканируйте QR-код';

  @override
  String get scanGuidance => 'Поместите QR-код клиента в рамку';

  @override
  String scanBranch(String branch) {
    return 'Филиал: $branch';
  }

  @override
  String get scanVerifying => 'Проверка на сервере…';

  @override
  String get scanLocating => 'Проверка местоположения…';

  @override
  String get scanConfirming => 'Регистрация обеда…';

  @override
  String get scanVerifiedTitle => 'QR-код подтверждён';

  @override
  String get scanVerifiedHint => 'Убедитесь, что выдаёте правильное блюдо, затем подтвердите.';

  @override
  String get scanCustomer => 'Клиент';

  @override
  String get scanPlan => 'Подписка';

  @override
  String get scanRestaurant => 'Ресторан';

  @override
  String get scanBranchLabel => 'Филиал';

  @override
  String get scanMenu => 'Обеденное меню';

  @override
  String get scanItems => 'Состав';

  @override
  String get scanRemainingToday => 'Осталось сегодня';

  @override
  String scanValidFor(int seconds) {
    return 'Осталось $seconds с на подтверждение';
  }

  @override
  String get scanConfirmLunch => 'Подтвердить обед';

  @override
  String get scanCancel => 'Отмена';

  @override
  String get scanRedeemedTitle => 'Обед зарегистрирован';

  @override
  String scanReference(String reference) {
    return 'Номер: $reference';
  }

  @override
  String get scanNext => 'Следующий клиент';

  @override
  String get scanFailedTitle => 'Не принято';

  @override
  String get scanVerificationExpired => 'Время подтверждения истекло. Отсканируйте код снова.';

  @override
  String get scanNotOurCode => 'Это не QR-код Business Lunch.';

  @override
  String get scanCameraDenied => 'Нет доступа к камере. Разрешите его в настройках.';

  @override
  String get scanCameraUnavailable => 'Не удалось запустить камеру.';

  @override
  String get scanTorch => 'Фонарик';

  @override
  String get scanSwitchCamera => 'Сменить камеру';

  @override
  String get scanNoBranch => 'Выберите филиал перед сканированием.';

  @override
  String get errQR_EXPIRED => 'Срок QR-кода истёк. Попросите клиента создать новый.';

  @override
  String get errQR_ALREADY_USED => 'Этот QR-код уже использован.';

  @override
  String get errQR_ALREADY_SCANNED => 'Этот QR-код уже обрабатывается другим сотрудником.';

  @override
  String get errQR_INVALID => 'Недействительный QR-код.';

  @override
  String get errQR_REVOKED => 'Код заменён. Попросите клиента показать новый.';

  @override
  String get errQR_FAILED => 'Этот QR-код больше нельзя использовать.';

  @override
  String get errQR_BRANCH_MISMATCH => 'Код создан для другого филиала.';

  @override
  String get errSUBSCRIPTION_NOT_ACTIVE => 'Подписка клиента неактивна или истекла.';

  @override
  String get errMENU_NOT_IN_PLAN => 'Это меню не входит в план клиента.';

  @override
  String get errBRANCH_NOT_AUTHORIZED => 'У вас нет права выдавать обеды в этом филиале.';

  @override
  String get errSCANNER_DEVICE_NOT_AUTHORIZED => 'Сканировать можно только с устройства входа. Войдите снова.';

  @override
  String get errSTAFF_ACCESS_DISABLED => 'Доступ сотрудника отключён.';

  @override
  String errLOCATION_OUT_OF_RANGE(String distance) {
    return 'Устройство слишком далеко от филиала ($distance).';
  }

  @override
  String get errLOCATION_MOCKED => 'Обнаружено поддельное местоположение.';

  @override
  String get errLOCATION_ACCURACY => 'Недостаточная точность геолокации. Повторите.';

  @override
  String get errLOCATION_STALE => 'Данные о местоположении устарели. Повторите.';

  @override
  String get errLOCATION_REJECTED => 'Местоположение не подтверждено. Проверьте часы и GPS.';

  @override
  String get errDAILY_LIMIT_REACHED => 'Клиент исчерпал дневной лимит обедов.';

  @override
  String get errMONTHLY_LIMIT_REACHED => 'Клиент исчерпал месячный лимит обедов.';

  @override
  String get errTOTAL_LIMIT_REACHED => 'Клиент использовал все обеды подписки.';

  @override
  String get errLUNCH_NOT_AVAILABLE => 'Этот обед сейчас недоступен.';

  @override
  String get errCUSTOMER_INACTIVE => 'Аккаунт клиента неактивен.';

  @override
  String get errINVALID_VERIFICATION => 'Подтверждение недействительно для вашей сессии. Отсканируйте снова.';

  @override
  String get errREDEMPTION_IN_PROGRESS => 'Операция ещё выполняется. Подождите.';

  @override
  String get errINVALID_CREDENTIALS => 'Неверный телефон/почта или пароль.';

  @override
  String get errINVALID_RESET_TOKEN => 'Код восстановления неверен или истёк.';

  @override
  String get errMISSING_PERMISSION => 'У вас нет разрешения на это действие.';

  @override
  String get errNoInternet => 'Нет подключения к интернету.';

  @override
  String get errTimeout => 'Сервер не отвечает. Повторите.';

  @override
  String get errServer => 'Ошибка на сервере. Повторите позже.';

  @override
  String get errUnauthorized => 'Войдите снова.';

  @override
  String get errForbidden => 'У вас нет доступа к этому действию.';

  @override
  String get errNotFound => 'Не найдено.';

  @override
  String get errConflict => 'Это уже выполнено.';

  @override
  String get errValidation => 'Проверьте данные.';

  @override
  String get errTooManyRequests => 'Слишком много попыток. Подождите минуту.';

  @override
  String get errUnknown => 'Произошла непредвиденная ошибка.';

  @override
  String get locationDisabled => 'Геолокация выключена. Включите GPS.';

  @override
  String get locationDenied => 'Нет доступа к геолокации. Нужно подтвердить, что вы в филиале.';

  @override
  String get locationDeniedForever => 'Доступ к геолокации запрещён. Разрешите в настройках.';

  @override
  String get locationUnavailable => 'Не удалось определить местоположение. Повторите.';

  @override
  String get locationAccuracy => 'Недостаточная точность. Подождите.';

  @override
  String distanceMeters(String meters) {
    return '$meters м';
  }

  @override
  String distanceKm(String km) {
    return '$km км';
  }

  @override
  String get historyTitle => 'История операций';

  @override
  String get historyEmpty => 'Нет обедов за этот период';

  @override
  String get historyToday => 'Сегодня';

  @override
  String get historyYesterday => 'Вчера';

  @override
  String get historyLast7 => 'Последние 7 дней';

  @override
  String get historyLast30 => 'Последние 30 дней';

  @override
  String get historyCustom => 'Выбрать даты';

  @override
  String get historyMenu => 'Меню';

  @override
  String get historyAllMenus => 'Все меню';

  @override
  String get historyStatus => 'Статус';

  @override
  String get historyCompleted => 'Завершён';

  @override
  String get historyCancelled => 'Отменён';

  @override
  String historyStaff(String name) {
    return 'Сотрудник: $name';
  }

  @override
  String historyPayout(String amount) {
    return 'Выплата: $amount';
  }

  @override
  String get statsTitle => 'Статистика';

  @override
  String get statsToday => 'Сегодня';

  @override
  String get statsWeek => 'Последние 7 дней';

  @override
  String get statsMonth => 'Этот месяц';

  @override
  String get statsRedemptions => 'Обеды';

  @override
  String get statsPayout => 'Ожидаемая выплата';

  @override
  String get statsFailed => 'Неудачные проверки';

  @override
  String get statsDaily => 'Обеды по дням (30 дней)';

  @override
  String get statsTopMenus => 'Популярные меню (этот месяц)';

  @override
  String get statsFailureReasons => 'Причины отказов (30 дней)';

  @override
  String get statsNoData => 'Нет данных';

  @override
  String get statsRestricted => 'Статистика доступна владельцам и менеджерам.';

  @override
  String get staffTitle => 'Сотрудники';

  @override
  String get staffEmpty => 'Сотрудники не найдены';

  @override
  String get staffBranches => 'Филиалы';

  @override
  String staffLastLogin(String date) {
    return 'Последний вход: $date';
  }

  @override
  String get staffNeverLoggedIn => 'Ещё не входил';

  @override
  String get staffStatusACTIVE => 'Активен';

  @override
  String get staffStatusSUSPENDED => 'Приостановлен';

  @override
  String get staffStatusDISABLED => 'Отключён';

  @override
  String get staffReadOnlyNote => 'Аккаунты сотрудников создают и меняют администраторы платформы.';

  @override
  String get staffSearch => 'Имя или телефон';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsEmpty => 'Уведомлений нет';

  @override
  String get moreTitle => 'Ещё';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profileRole => 'Роль';

  @override
  String get profileRestaurant => 'Ресторан';

  @override
  String get profileLanguage => 'Язык';

  @override
  String get profileLogout => 'Выйти';

  @override
  String get profileLogoutConfirm => 'Выйти из аккаунта?';

  @override
  String get languageAz => 'Азербайджанский';

  @override
  String get languageEn => 'English';

  @override
  String get languageRu => 'Русский';
}
