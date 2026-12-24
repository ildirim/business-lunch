// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Business Lunch';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonContinue => 'Продолжить';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get commonConfirm => 'Подтвердить';

  @override
  String get commonSeeAll => 'Все';

  @override
  String get commonUnlimited => 'Без ограничений';

  @override
  String get commonOptional => 'Необязательно';

  @override
  String get commonApply => 'Применить';

  @override
  String get commonReset => 'Сбросить';

  @override
  String get commonNext => 'Далее';

  @override
  String get commonSkip => 'Пропустить';

  @override
  String get commonOpenSettings => 'Открыть настройки';

  @override
  String get commonRefresh => 'Обновить';

  @override
  String get commonLoadMore => 'Загрузить ещё';

  @override
  String get commonNothingHere => 'Пока ничего нет';

  @override
  String get navHome => 'Главная';

  @override
  String get navDiscover => 'Рестораны';

  @override
  String get navPlans => 'Подписка';

  @override
  String get navHistory => 'История';

  @override
  String get navProfile => 'Профиль';

  @override
  String get onboardingTitle1 => 'Обед каждый рабочий день';

  @override
  String get onboardingBody1 => 'Одна подписка — обеды в ресторанах-партнёрах.';

  @override
  String get onboardingTitle2 => 'Рестораны рядом';

  @override
  String get onboardingBody2 => 'Находите меню из вашего плана на карте.';

  @override
  String get onboardingTitle3 => 'Оплата QR-кодом';

  @override
  String get onboardingBody3 => 'Покажите QR-код в ресторане — кассир его отсканирует.';

  @override
  String get onboardingStart => 'Начать';

  @override
  String get loginTitle => 'Вход';

  @override
  String get loginSubtitle => 'Войдите в свой аккаунт';

  @override
  String get loginIdentifierLabel => 'Эл. почта или телефон';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get loginButton => 'Войти';

  @override
  String get loginForgot => 'Забыли пароль?';

  @override
  String get loginNoAccount => 'Нет аккаунта?';

  @override
  String get loginCreateAccount => 'Зарегистрируйтесь';

  @override
  String get registerTitle => 'Регистрация';

  @override
  String get registerTypePersonal => 'Личный';

  @override
  String get registerTypeCorporate => 'Корпоративный';

  @override
  String get registerCorporateHint => 'Введите код приглашения, который компания отправила на вашу почту. Код работает только с этим адресом.';

  @override
  String get fullNameLabel => 'Имя и фамилия';

  @override
  String get phoneLabel => 'Номер телефона';

  @override
  String get phoneHint => '+994501234567';

  @override
  String get emailLabel => 'Эл. почта';

  @override
  String get invitationCodeLabel => 'Код приглашения';

  @override
  String get passwordHint => 'Не менее 10 символов, буквы и цифры';

  @override
  String get confirmPasswordLabel => 'Повторите пароль';

  @override
  String get registerButton => 'Создать аккаунт';

  @override
  String get registerHaveAccount => 'Уже есть аккаунт?';

  @override
  String get forgotTitle => 'Восстановление пароля';

  @override
  String get forgotBody => 'Введите почту или телефон. Если аккаунт существует, мы отправим код.';

  @override
  String get forgotSend => 'Отправить код';

  @override
  String get forgotHaveCode => 'У меня есть код';

  @override
  String get resetTitle => 'Новый пароль';

  @override
  String get resetCodeLabel => 'Код восстановления';

  @override
  String get newPasswordLabel => 'Новый пароль';

  @override
  String get resetButton => 'Сменить пароль';

  @override
  String get resetDone => 'Пароль изменён. Войдите с новым паролем.';

  @override
  String get verifyTitle => 'Подтверждение';

  @override
  String get verifyEmail => 'Подтвердить почту';

  @override
  String get verifyPhone => 'Подтвердить телефон';

  @override
  String verifyCodeSent(String destination) {
    return 'Код отправлен на $destination';
  }

  @override
  String get verifyCodeLabel => '6-значный код';

  @override
  String get verifySendCode => 'Отправить код';

  @override
  String get verified => 'Подтверждено';

  @override
  String get notVerified => 'Не подтверждено';

  @override
  String get verifySuccess => 'Успешно подтверждено';

  @override
  String get validationRequired => 'Обязательное поле';

  @override
  String get validationEmail => 'Введите корректную почту';

  @override
  String get validationPhone => 'Введите номер в международном формате: +994…';

  @override
  String get validationPassword => 'Не менее 10 символов, буквы и цифры';

  @override
  String get validationPasswordMismatch => 'Пароли не совпадают';

  @override
  String get validationInvitationCode => 'Код состоит из 10 символов';

  @override
  String get validationCode => 'Введите 6-значный код';

  @override
  String get deviceTitle => 'Подтвердите это устройство';

  @override
  String get deviceBody =>
      'Из соображений безопасности аккаунт может быть активен только на одном устройстве. Продолжив, вы выйдете на всех остальных устройствах.';

  @override
  String get deviceWhy => 'Это не позволяет использовать ваши QR-коды на чужом телефоне.';

  @override
  String get deviceBindButton => 'Использовать это устройство';

  @override
  String get deviceSignOutInstead => 'Выйти из аккаунта';

  @override
  String get noticeSessionRevoked => 'Аккаунт активирован на другом устройстве, поэтому здесь выполнен выход.';

  @override
  String get noticeSessionExpired => 'Сессия истекла. Войдите снова.';

  @override
  String get noticeAccountInactive => 'Ваш аккаунт деактивирован. Обратитесь в поддержку.';

  @override
  String homeGreeting(String name) {
    return 'Здравствуйте, $name';
  }

  @override
  String get homeNoSubscriptionTitle => 'Нет активной подписки';

  @override
  String get homeNoSubscriptionBody => 'Выберите план, чтобы начать обедать.';

  @override
  String get homeChoosePlan => 'Выбрать план';

  @override
  String homeValidUntil(String date) {
    return 'Действует до $date';
  }

  @override
  String get homeRemainingToday => 'Сегодня';

  @override
  String get homeRemainingMonth => 'В этом месяце';

  @override
  String get homeRemainingTotal => 'Всего';

  @override
  String get homeLunchesLeft => 'Осталось обедов';

  @override
  String get homeTodayAvailability => 'Обед сегодня';

  @override
  String homeServingNow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ресторанов подают обед сейчас',
      few: '$count ресторана подают обед сейчас',
      one: '$count ресторан подаёт обед сейчас',
      zero: 'Сейчас обеды из вашего плана не подают',
    );
    return '$_temp0';
  }

  @override
  String get homeNoLunchToday => 'Лимит на сегодня исчерпан';

  @override
  String get homeGetLunch => 'QR для обеда';

  @override
  String get homeNearby => 'Рядом';

  @override
  String get homeRecommended => 'Рекомендуем';

  @override
  String get homeRecommendedHint => 'Входят в ваш план и сейчас подают обед';

  @override
  String get homeRecent => 'Недавно посещённые';

  @override
  String get homePendingPayment => 'Ожидается оплата';

  @override
  String get homeLocationOff => 'Разрешите доступ к геолокации, чтобы видеть рестораны рядом.';

  @override
  String get discoverTitle => 'Рестораны';

  @override
  String get discoverSearchHint => 'Название ресторана';

  @override
  String get discoverList => 'Список';

  @override
  String get discoverMap => 'Карта';

  @override
  String get discoverEligibleOnly => 'В моём плане';

  @override
  String get discoverAvailableNow => 'Подают сейчас';

  @override
  String get discoverSort => 'Сортировка';

  @override
  String get discoverSortDistance => 'По расстоянию';

  @override
  String get discoverSortName => 'По названию';

  @override
  String discoverRadius(String km) {
    return 'Радиус: $km км';
  }

  @override
  String get discoverAreaNearMe => 'Рядом со мной';

  @override
  String get discoverAreaCity => 'Город';

  @override
  String get discoverAreaMap => 'Область на карте';

  @override
  String get discoverSearchThisArea => 'Искать в этой области';

  @override
  String get discoverCityHint => 'Напр. Баку';

  @override
  String get discoverEmpty => 'Рестораны не найдены';

  @override
  String get discoverEmptyBody => 'Измените фильтры или увеличьте радиус.';

  @override
  String distanceMeters(String meters) {
    return '$meters м';
  }

  @override
  String distanceKm(String km) {
    return '$km км';
  }

  @override
  String eligibleMenus(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count меню в вашем плане',
      few: '$count меню в вашем плане',
      one: '$count меню в вашем плане',
      zero: 'Нет меню из вашего плана',
    );
    return '$_temp0';
  }

  @override
  String get servingNow => 'Сейчас подают обед';

  @override
  String get notServingNow => 'Сейчас обед не подают';

  @override
  String branchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count филиалов', few: '$count филиала', one: '$count филиал');
    return '$_temp0';
  }

  @override
  String lunchHours(String start, String end) {
    return 'Обед: $start–$end';
  }

  @override
  String get restaurantBranches => 'Филиалы';

  @override
  String get branchOpeningHours => 'Часы работы';

  @override
  String get branchMenus => 'Обеденные меню';

  @override
  String get branchNoMenus => 'В этом филиале пока нет меню';

  @override
  String get branchNoLunch => 'Этот филиал сейчас не подаёт обеды';

  @override
  String get menuIncluded => 'Входит в ваш план';

  @override
  String get menuUpgradeRequired => 'Нужен другой план';

  @override
  String get menuSubscriptionRequired => 'Нужна подписка';

  @override
  String get menuUnavailable => 'Сейчас недоступно';

  @override
  String get reasonRestaurantInactive => 'Ресторан временно не работает';

  @override
  String get reasonBranchInactive => 'Филиал закрыт';

  @override
  String get reasonLunchNotOffered => 'Филиал не подаёт обеды';

  @override
  String get reasonMenuInactive => 'Меню неактивно';

  @override
  String get reasonNotYetValid => 'Меню ещё не начало действовать';

  @override
  String get reasonExpired => 'Срок действия меню истёк';

  @override
  String get reasonNotServedToday => 'Сегодня не подаётся';

  @override
  String get reasonOutsideHours => 'Вне обеденных часов';

  @override
  String get menuItems => 'Состав меню';

  @override
  String get menuRegularPrice => 'Стоимость';

  @override
  String menuServedOn(String days, String start, String end) {
    return 'Подаётся: $days, $start–$end';
  }

  @override
  String get menuGetQr => 'QR для этого меню';

  @override
  String menuNotIncludedExplanation(String plan) {
    return 'Это меню не входит в ваш план «$plan». Чтобы получить его, перейдите на один из планов ниже.';
  }

  @override
  String get menuNoSubscriptionExplanation => 'Оформите план с этим меню, чтобы обедать здесь.';

  @override
  String get menuUpgradeOptions => 'Планы с этим меню';

  @override
  String get menuNoUpgradeOptions => 'Сейчас нет планов в продаже с этим меню.';

  @override
  String get menuSelect => 'Выберите меню';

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
  String get everyDay => 'Каждый день';

  @override
  String get qrTitle => 'QR-код для обеда';

  @override
  String get qrLocating => 'Определяем ваше местоположение…';

  @override
  String get qrGenerating => 'Создаём защищённый код…';

  @override
  String get qrShowToStaff => 'Покажите код кассиру';

  @override
  String qrExpiresIn(int seconds) {
    return 'Действует ещё $seconds с';
  }

  @override
  String get qrExpired => 'Срок действия кода истёк';

  @override
  String get qrGenerateAgain => 'Создать новый код';

  @override
  String get qrAutoRefreshed => 'Код обновлён автоматически';

  @override
  String get qrRefreshLimitReached => 'Коды не обновляются бесконечно. Создайте новый, когда будете готовы.';

  @override
  String get qrScanned => 'Кассир подтверждает…';

  @override
  String get qrRedeemedTitle => 'Приятного аппетита!';

  @override
  String get qrRedeemedBody => 'Обед зарегистрирован.';

  @override
  String get qrSecurityNote => 'Код действует 30 секунд, один раз и только в этом филиале.';

  @override
  String get qrDone => 'Готово';

  @override
  String get qrPreparing => 'Подготовка';

  @override
  String get locationDisabled => 'Геолокация выключена. Включите GPS.';

  @override
  String get locationDenied => 'Нет доступа к геолокации. Нам нужно подтвердить, что вы в ресторане.';

  @override
  String get locationDeniedForever => 'Доступ к геолокации запрещён. Разрешите его в настройках приложения.';

  @override
  String get locationUnavailable => 'Не удалось определить местоположение. Выйдите на открытое место и повторите.';

  @override
  String get locationAccuracy => 'Недостаточная точность геолокации. Подождите и попробуйте снова.';

  @override
  String locationTooFar(String distance) {
    return 'Вы слишком далеко от ресторана ($distance). Нужно быть в пределах 200 метров от филиала.';
  }

  @override
  String get locationMocked => 'Обнаружено поддельное местоположение. Отключите приложения подмены геолокации.';

  @override
  String get locationStale => 'Данные о местоположении устарели. Попробуйте снова.';

  @override
  String get locationRejected => 'Не удалось подтвердить местоположение. Проверьте часы устройства и GPS.';

  @override
  String get errorNoInternet => 'Нет подключения к интернету.';

  @override
  String get errorTimeout => 'Сервер не отвечает. Повторите позже.';

  @override
  String get errorServer => 'Ошибка на сервере. Повторите позже.';

  @override
  String get errorUnauthorized => 'Войдите снова.';

  @override
  String get errorForbidden => 'У вас нет доступа к этому действию.';

  @override
  String get errorNotFound => 'Не найдено.';

  @override
  String get errorConflict => 'Это уже выполнено.';

  @override
  String get errorValidation => 'Проверьте введённые данные.';

  @override
  String get errorTooManyRequests => 'Слишком много попыток. Подождите минуту.';

  @override
  String get errorUnknown => 'Произошла непредвиденная ошибка.';

  @override
  String get errorInvalidCredentials => 'Неверная почта/телефон или пароль.';

  @override
  String get errorAccountExists => 'Аккаунт с этой почтой или телефоном уже существует.';

  @override
  String get errorInvalidInvitation => 'Код приглашения неверен, истёк или выдан для другой почты.';

  @override
  String get errorCompanyInactive => 'Аккаунт компании неактивен.';

  @override
  String get errorAlreadyMember => 'Вы уже состоите в компании.';

  @override
  String get errorDeviceNotVerified => 'Это устройство не подтверждено для аккаунта. Подтвердите его снова.';

  @override
  String get errorReauthFailed => 'Неверный пароль.';

  @override
  String get errorNoActiveSubscription => 'Нет активной подписки или её срок истёк.';

  @override
  String get errorMenuNotInPlan => 'Это меню не входит в вашу подписку.';

  @override
  String get errorMenuNotAtBranch => 'Это меню не подаётся в выбранном филиале.';

  @override
  String get errorLunchNotAvailable => 'Этот обед сейчас недоступен.';

  @override
  String get errorDailyLimit => 'Лимит обедов на сегодня исчерпан.';

  @override
  String get errorMonthlyLimit => 'Лимит обедов на этот месяц исчерпан.';

  @override
  String get errorTotalLimit => 'Все обеды по подписке использованы.';

  @override
  String get errorQrExpired => 'Срок QR-кода истёк. Создайте новый.';

  @override
  String get errorSubscriptionActive => 'У вас уже есть активная подписка.';

  @override
  String get errorPlanNotAvailable => 'Этот план сейчас не продаётся.';

  @override
  String get errorCompanyBilling => 'Оплата компании ещё не настроена. Обратитесь к администратору компании.';

  @override
  String get errorInvalidResetToken => 'Код восстановления неверен или истёк.';

  @override
  String get errorInvalidVerificationCode => 'Код неверен или истёк.';

  @override
  String get errorAlreadyVerified => 'Уже подтверждено.';

  @override
  String get errorTooManyCodes => 'Запрошено слишком много кодов. Повторите позже.';

  @override
  String get errorPaymentProvider => 'Платёжный сервис недоступен. Деньги не списаны, попробуйте снова.';

  @override
  String get errorNoPendingPurchase => 'Нет покупки, ожидающей оплаты.';

  @override
  String get errorEmailLocked => 'Сотрудники компании не могут менять почту.';

  @override
  String get promoNotFound => 'Такого промокода нет.';

  @override
  String get promoInactive => 'Промокод неактивен.';

  @override
  String get promoNotStarted => 'Промокод ещё не действует.';

  @override
  String get promoExpired => 'Срок промокода истёк.';

  @override
  String get promoNotApplicable => 'Промокод не действует для этого плана.';

  @override
  String get promoCurrency => 'Промокод не действует для этой валюты.';

  @override
  String get promoMinPurchase => 'Цена плана ниже минимальной для этого кода.';

  @override
  String get promoUsageLimit => 'Лимит промокода исчерпан.';

  @override
  String get promoUserLimit => 'Вы уже использовали этот промокод.';

  @override
  String get plansTitle => 'Подписка';

  @override
  String get plansMySubscription => 'Моя подписка';

  @override
  String get plansAvailable => 'Планы';

  @override
  String get plansCompare => 'Сравнить';

  @override
  String get plansCompareHint => 'Выберите минимум два плана для сравнения';

  @override
  String plansDuration(int months) {
    String _temp0 = intl.Intl.pluralLogic(months, locale: localeName, other: '$months месяцев', few: '$months месяца', one: '$months месяц');
    return '$_temp0';
  }

  @override
  String get plansLimitDaily => 'В день';

  @override
  String get plansLimitMonthly => 'В месяц';

  @override
  String get plansLimitTotal => 'Всего';

  @override
  String get plansLunchLimits => 'Лимиты обедов';

  @override
  String plansMenuCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count меню', few: '$count меню', one: '$count меню');
    return '$_temp0';
  }

  @override
  String get plansIncludedMenus => 'Включённые рестораны и меню';

  @override
  String get plansBuy => 'Оформить план';

  @override
  String get plansEmpty => 'Сейчас нет планов в продаже';

  @override
  String get plansPrice => 'Цена';

  @override
  String get plansDurationLabel => 'Срок';

  @override
  String get plansRestaurants => 'Рестораны';

  @override
  String get plansCurrent => 'Текущий план';

  @override
  String get checkoutTitle => 'Подтверждение покупки';

  @override
  String get checkoutPromoLabel => 'Промокод';

  @override
  String get checkoutApplyPromo => 'Применить';

  @override
  String get checkoutPromoApplied => 'Промокод применён';

  @override
  String get checkoutListPrice => 'Цена плана';

  @override
  String get checkoutDiscount => 'Скидка';

  @override
  String get checkoutTotal => 'Итого';

  @override
  String get checkoutYouPay => 'Вы платите';

  @override
  String get checkoutCompanyPays => 'Оплачивает компания';

  @override
  String get checkoutConfirm => 'Перейти к оплате';

  @override
  String get checkoutConfirmFree => 'Активировать';

  @override
  String get checkoutNote => 'Подписка активируется только после подтверждения оплаты платёжным провайдером.';

  @override
  String get checkoutReplacesPending => 'Предыдущая неоплаченная покупка будет отменена.';

  @override
  String get paymentTitle => 'Оплата';

  @override
  String get paymentPending => 'Ожидание оплаты';

  @override
  String get paymentPendingBody => 'Завершите оплату на платёжной странице. Статус обновится автоматически.';

  @override
  String get paymentAwaitingProvider => 'Ожидаем подтверждения платёжного провайдера.';

  @override
  String get paymentSucceeded => 'Оплата подтверждена';

  @override
  String get paymentSucceededBody => 'Подписка активна. Приятного аппетита!';

  @override
  String get paymentFailed => 'Оплата не прошла';

  @override
  String get paymentFailedBody => 'Деньги не списаны. Можно попробовать снова.';

  @override
  String get paymentCancelled => 'Оплата отменена';

  @override
  String get paymentOpenCheckout => 'Открыть страницу оплаты';

  @override
  String get paymentCheckoutFailed => 'Не удалось открыть страницу оплаты.';

  @override
  String get paymentCancel => 'Отменить покупку';

  @override
  String get paymentCancelConfirm => 'Отменить покупку? Оплата не будет списана.';

  @override
  String get paymentSandbox => 'Тестовая оплата (только для разработки)';

  @override
  String get paymentSandboxApprove => 'Подтвердить оплату';

  @override
  String get paymentSandboxDecline => 'Отклонить';

  @override
  String get paymentToHome => 'На главную';

  @override
  String get paymentTryAgain => 'Купить снова';

  @override
  String get subscriptionStatusACTIVE => 'Активна';

  @override
  String get subscriptionStatusPENDING_PAYMENT => 'Ожидает оплаты';

  @override
  String get subscriptionStatusEXPIRED => 'Истекла';

  @override
  String get subscriptionStatusCANCELLED => 'Отменена';

  @override
  String get subscriptionStatusSUSPENDED => 'Приостановлена';

  @override
  String get subscriptionHistory => 'История подписок';

  @override
  String subscriptionPeriod(String from, String to) {
    return '$from – $to';
  }

  @override
  String get subscriptionYouPaid => 'Вы оплатили';

  @override
  String get subscriptionCompanyShare => 'Доля компании';

  @override
  String get subscriptionNone => 'Подписок пока нет';

  @override
  String subscriptionExpiredNotice(String plan) {
    return 'Срок подписки «$plan» истёк. Выберите план, чтобы продолжить.';
  }

  @override
  String get historyTitle => 'История обедов';

  @override
  String get historyEmpty => 'Обедов пока нет';

  @override
  String get historyDates => 'Период';

  @override
  String get historyRestaurant => 'Ресторан';

  @override
  String get historyAllRestaurants => 'Все рестораны';

  @override
  String get historyCompleted => 'Завершён';

  @override
  String get historyCancelled => 'Отменён';

  @override
  String historyReference(String reference) {
    return 'Номер: $reference';
  }

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profilePersonal => 'Личные данные';

  @override
  String get profileAccountType => 'Тип аккаунта';

  @override
  String get accountTypeB2C => 'Личный';

  @override
  String get accountTypeB2B => 'Корпоративный';

  @override
  String get profileCompany => 'Компания';

  @override
  String get profilePaymentShare => 'Распределение оплаты';

  @override
  String get allocationUSER_PAYS_100 => '100% сотрудник';

  @override
  String get allocationSPLIT_50_50 => '50% сотрудник / 50% компания';

  @override
  String get allocationCOMPANY_PAYS_100 => '100% компания';

  @override
  String get allocationDefault => 'По умолчанию компании';

  @override
  String get profileJoinCompany => 'Присоединиться к компании';

  @override
  String get profileJoinCompanyHint => 'Введите код приглашения из письма компании.';

  @override
  String get profileJoined => 'Вы присоединились к компании';

  @override
  String get profileSubscription => 'Подписка';

  @override
  String get profileDevices => 'Устройства';

  @override
  String get profileSecurity => 'Безопасность';

  @override
  String get profileLanguage => 'Язык';

  @override
  String get profileLogout => 'Выйти';

  @override
  String get profileLogoutConfirm => 'Выйти из аккаунта?';

  @override
  String get profileEdit => 'Изменить';

  @override
  String get profileSaved => 'Сохранено';

  @override
  String get profileContactChangeNote => 'После смены почты или телефона их нужно подтвердить снова.';

  @override
  String get devicesTitle => 'Устройства';

  @override
  String get devicesThis => 'Это устройство';

  @override
  String get devicesActive => 'Активно';

  @override
  String get devicesRevoked => 'Отключено';

  @override
  String devicesBoundAt(String date) {
    return 'Привязано: $date';
  }

  @override
  String get devicesRevoke => 'Отвязать';

  @override
  String get devicesRevokeConfirm => 'Отвязать устройство? На нём будет выполнен выход.';

  @override
  String get devicesOnePolicy => 'Аккаунт может быть активен только на одном устройстве.';

  @override
  String get securityTitle => 'Безопасность';

  @override
  String get securityChangePassword => 'Сменить пароль';

  @override
  String get securityChangePasswordHint => 'Мы отправим код на вашу почту.';

  @override
  String get securityRebind => 'Подтвердить устройство снова';

  @override
  String get securityLocationNote =>
      'При создании QR-кода проверяется местоположение. Проверка GPS снижает риск мошенничества, но не даёт абсолютной защиты; подозрительные попытки фиксируются.';

  @override
  String get languageAz => 'Азербайджанский';

  @override
  String get languageEn => 'English';

  @override
  String get languageRu => 'Русский';

  @override
  String get profileVerification => 'Подтверждение';
}
