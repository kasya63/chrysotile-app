// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get send => 'Отправить';

  @override
  String get login => 'Войти';

  @override
  String get retry => 'Повторить';

  @override
  String get close => 'Закрыть';

  @override
  String get create => 'Создать';

  @override
  String get rename => 'Переименовать';

  @override
  String get edit => 'Редактировать';

  @override
  String get all => 'Все';

  @override
  String get clear => 'Очистить';

  @override
  String get discard => 'Отменить';

  @override
  String get news => 'Новости';

  @override
  String get newsItemFallback => 'Новость';

  @override
  String get dateFallback => 'Дата';

  @override
  String get loadFailed => 'Не удалось загрузить данные';

  @override
  String get comingSoon => 'Раздел скоро появится.';

  @override
  String get navHome => 'Главная';

  @override
  String get navBookmarks => 'Закладки';

  @override
  String get navMore => 'Ещё';

  @override
  String get textSizeSmall => 'Маленький';

  @override
  String get textSizeMedium => 'Средний';

  @override
  String get textSizeLarge => 'Большой';

  @override
  String get pushChannelName => 'Новости';

  @override
  String get pushChannelDescription => 'Уведомления о новых публикациях';

  @override
  String get errGeneric => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get errBadCredentials => 'Неверный email или пароль.';

  @override
  String get errLoginLocked =>
      'Вход временно ограничен из-за неудачных попыток. Попробуйте через несколько минут.';

  @override
  String get errTimeout => 'Сервер долго не отвечает. Попробуйте ещё раз.';

  @override
  String get errNoConnection =>
      'Нет соединения с сервером. Проверьте интернет.';

  @override
  String get errTls => 'Не удалось установить защищённое соединение.';

  @override
  String get errCancelled => 'Запрос отменён.';

  @override
  String get errTooManyRequests =>
      'Слишком много запросов. Попробуйте через несколько минут.';

  @override
  String get errServerUnavailable =>
      'Сервер временно недоступен. Попробуйте позже.';

  @override
  String errRequestFailed(int code) {
    return 'Не удалось выполнить запрос (код $code).';
  }

  @override
  String get loginTitle => 'Вход';

  @override
  String get loginIntro =>
      'Войдите, чтобы комментировать и пользоваться профилем.';

  @override
  String get emailInvalid => 'Введите корректный email';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get passwordMin => 'Минимум 8 символов';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get acceptTermsRequired =>
      'Чтобы продолжить, примите условия использования и политику конфиденциальности.';

  @override
  String get registerTitle => 'Регистрация';

  @override
  String get registerIntro => 'Чтобы комментировать новости.';

  @override
  String get addProfilePhoto => 'Добавить фото профиля';

  @override
  String get addPhotoOptional => 'Добавить фото (необязательно)';

  @override
  String get changePhoto => 'Сменить фото';

  @override
  String get firstNameRequiredLabel => 'Имя *';

  @override
  String get firstNameRequired => 'Укажите имя';

  @override
  String get firstNameLabel => 'Имя';

  @override
  String get lastNameLabel => 'Фамилия';

  @override
  String get passwordRequiredLabel => 'Пароль *';

  @override
  String get passwordHelper => 'Не меньше 8 символов';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get acceptPrefix => 'Принимаю ';

  @override
  String get acceptAnd => ' и ';

  @override
  String get termsLink => 'Условия использования';

  @override
  String get privacyLink => 'Политику конфиденциальности';

  @override
  String get termsOfUse => 'Условия использования';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get materialsRules => 'Правила использования материалов';

  @override
  String get registerButton => 'Зарегистрироваться';

  @override
  String get searchTitle => 'Поиск';

  @override
  String get searchHint => 'Поиск новостей...';

  @override
  String get searchPopular => 'Популярные запросы';

  @override
  String get searchRecent => 'Недавние';

  @override
  String get searchHistoryEmpty => 'История пуста';

  @override
  String get searchResults => 'Результаты';

  @override
  String get searchMinChars => 'Введите минимум 2 символа';

  @override
  String get searchNothingFound => 'Ничего не найдено';

  @override
  String get saveToNotes => 'Сохранить в заметки';

  @override
  String get toNotes => 'В заметки';

  @override
  String get noFolder => 'Без папки';

  @override
  String get readLaterFolder => 'Читать позже';

  @override
  String get myNotes => 'Мои заметки';

  @override
  String get notesStatLabel => 'Заметок';

  @override
  String get recentNotes => 'Недавние заметки';

  @override
  String get notesEmpty =>
      'Пока нет заметок. Сохраняйте новости закладкой на карточке.';

  @override
  String get folders => 'Папки';

  @override
  String get newFolderShort => 'Новая';

  @override
  String get foldersHint =>
      'Создайте папку и раскладывайте заметки как удобно.';

  @override
  String get allNotes => 'Все заметки';

  @override
  String get newFolder => 'Новая папка';

  @override
  String get folderNameHint => 'Название папки';

  @override
  String get renameFolder => 'Переименовать папку';

  @override
  String get noteActions => 'Действия с заметкой';

  @override
  String get removeFromNotes => 'Убрать из заметок';

  @override
  String get folderEmpty => 'В этой папке пока пусто';

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заметки',
      many: '$count заметок',
      few: '$count заметки',
      one: '$count заметка',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingTextSize => 'Размер текста в новостях';

  @override
  String get settingFont => 'Шрифт';

  @override
  String get settingBodyFont => 'Шрифт текста статей';

  @override
  String get settingTheme => 'Тема';

  @override
  String get settingLanguage => 'Язык';

  @override
  String get languageSystem => 'Как в телефоне';

  @override
  String get settingPush => 'Push-уведомления';

  @override
  String get settingPushTopics => 'Рубрики, о которых присылать уведомления';

  @override
  String get themeAuto => 'Авто';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get bodyFontApp => 'Как в приложении';

  @override
  String get bodyFontSerif => 'PT Serif (с засечками)';

  @override
  String get pushDeniedSystem =>
      'Уведомления запрещены в настройках телефона. Разрешите их для Chrysotile News.';

  @override
  String get pushEnableFailed =>
      'Не удалось включить уведомления. Попробуйте ещё раз.';

  @override
  String get clearCache => 'Очистить кэш приложения';

  @override
  String cacheSizeMb(int size) {
    return '~$size МБ';
  }

  @override
  String get cacheCleared => 'Кэш очищен';

  @override
  String get topicMain => 'Главное';

  @override
  String get topicCountry => 'В стране';

  @override
  String get topicRegion => 'В регионе';

  @override
  String get topicPeople => 'Люди';

  @override
  String get topicSociety => 'Общество';

  @override
  String get topicSpecial => 'Спецпроекты';

  @override
  String get moreTitle => 'Ещё';

  @override
  String get appSettings => 'Настройки приложения';

  @override
  String get editProfile => 'Редактировать профиль';

  @override
  String get blockedUsers => 'Заблокированные пользователи';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get logout => 'Выйти';

  @override
  String get feedback => 'Обратная связь';

  @override
  String get guest => 'Гость';

  @override
  String get loginToComment => 'Войдите, чтобы комментировать';

  @override
  String get editorialAndAds => 'Редакция и реклама';

  @override
  String get call => 'Позвонить';

  @override
  String get rateUp => 'вырос';

  @override
  String get rateDown => 'снизился';

  @override
  String ratesTitle(String date) {
    return 'Курсы Нацбанка РК на $date';
  }

  @override
  String versionLine(String site, String version) {
    return '$site · версия $version';
  }

  @override
  String get deleteAccountQuestion => 'Удалить аккаунт?';

  @override
  String get deleteAccountWarning =>
      'Профиль, аватар и доступ по этому email будут удалены без возможности восстановления. Комментарии останутся как от «Удалённого пользователя».';

  @override
  String get enterPasswordToConfirm => 'Введите пароль для подтверждения';

  @override
  String get deleteAccountFailed => 'Не удалось удалить аккаунт';

  @override
  String get accountDeleted => 'Аккаунт удалён';

  @override
  String get blockedEmpty =>
      'Вы никого не блокировали.\nЗаблокировать автора можно в меню «⋮» у его комментария.';

  @override
  String get userFallback => 'Пользователь';

  @override
  String userUnblocked(String name) {
    return '$name разблокирован';
  }

  @override
  String get unblock => 'Разблокировать';

  @override
  String get profileSaved => 'Профиль сохранён';

  @override
  String get nameOrSurnameRequired => 'Укажите имя или фамилию';

  @override
  String get reportReasonAbuse => 'Оскорбления или травля';

  @override
  String get reportReasonSpam => 'Спам или реклама';

  @override
  String get reportReasonFalse => 'Недостоверная информация';

  @override
  String get reportReasonOther => 'Другое';

  @override
  String get commentSentForReview =>
      'Комментарий отправлен — он появится после проверки редакцией';

  @override
  String get commentSendFailed => 'Не удалось отправить комментарий';

  @override
  String get loginToRate => 'Войдите, чтобы оценивать комментарии';

  @override
  String get rateSaveFailed => 'Не удалось сохранить оценку';

  @override
  String get commentEdited => 'Комментарий изменён';

  @override
  String get commentEditFailed => 'Не удалось изменить комментарий';

  @override
  String get deleteCommentQuestion => 'Удалить комментарий?';

  @override
  String get cannotUndo => 'Это действие нельзя отменить.';

  @override
  String get commentDeleted => 'Комментарий удалён';

  @override
  String get commentDeleteFailed => 'Не удалось удалить комментарий';

  @override
  String get reportSent =>
      'Жалоба отправлена, редакция рассмотрит её в течение 24 часов';

  @override
  String get reportSendFailed =>
      'Комментарий скрыт, но жалобу отправить не удалось. Попробуйте позже или напишите в «Обратную связь».';

  @override
  String blockUserQuestion(String name) {
    return 'Заблокировать $name?';
  }

  @override
  String get blockUserExplain =>
      'Вы больше не увидите комментарии этого пользователя. Редакция получит уведомление и проверит его комментарии. Разблокировать можно в «Ещё» → «Заблокированные пользователи».';

  @override
  String get block => 'Заблокировать';

  @override
  String get userBlocked => 'Пользователь заблокирован';

  @override
  String get comments => 'Комментарии';

  @override
  String get loginToLeaveComment =>
      'Чтобы оставить комментарий, войдите в аккаунт.';

  @override
  String replyTo(String name) {
    return 'Ответ для $name';
  }

  @override
  String get cancelReply => 'Отменить ответ';

  @override
  String get yourComment => 'Ваш комментарий…';

  @override
  String get yourReply => 'Ваш ответ…';

  @override
  String get commentsLoadFailed => 'Не удалось загрузить комментарии';

  @override
  String get noComments => 'Пока нет комментариев';

  @override
  String get actions => 'Действия';

  @override
  String get report => 'Пожаловаться';

  @override
  String get blockUser => 'Заблокировать пользователя';

  @override
  String get pendingReview => 'На проверке у редакции';

  @override
  String get like => 'Нравится';

  @override
  String get dislike => 'Не нравится';

  @override
  String get reply => 'Ответить';

  @override
  String get editComment => 'Редактировать комментарий';

  @override
  String get reportComment => 'Пожаловаться на комментарий';

  @override
  String get reportDetailsLabel => 'Комментарий (необязательно)';

  @override
  String get reportExplain =>
      'Комментарий будет скрыт у вас. Редакция рассмотрит жалобу в течение 24 часов.';

  @override
  String get categoriesTitle => 'Рубрики';

  @override
  String get categoriesEmpty => 'Рубрики пока пусты';

  @override
  String materialsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count материала',
      many: '$count материалов',
      few: '$count материала',
      one: '$count материал',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'В этой рубрике пока нет материалов';

  @override
  String get documentLoadFailed => 'Не удалось загрузить документ.';

  @override
  String get textSize => 'Размер текста';

  @override
  String readingMinutes(int min) {
    return '~$min мин';
  }

  @override
  String viewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count просмотра',
      many: '$count просмотров',
      few: '$count просмотра',
      one: '$count просмотр',
    );
    return '$_temp0';
  }

  @override
  String viewsShort(int count) {
    return '$count просм.';
  }

  @override
  String get readAlso => 'Читайте также';

  @override
  String get share => 'Поделиться';

  @override
  String get removeFromBookmarks => 'Убрать из закладок';

  @override
  String get addToBookmarks => 'В закладки';

  @override
  String get badgeNew => 'Новое';

  @override
  String get consentRequired => 'Нужно согласие на обработку данных.';

  @override
  String get messageSent => 'Сообщение отправлено';

  @override
  String get writeToUs => 'Напишите нам';

  @override
  String get phoneLabel => 'Телефон';

  @override
  String get phoneRequired => 'Укажите телефон';

  @override
  String get emailInvalidFeedback => 'Укажите корректный email';

  @override
  String get messageLabel => 'Сообщение';

  @override
  String get messageRequired => 'Напишите сообщение';

  @override
  String get consentText =>
      'Я подтверждаю согласие на обработку данных и принимаю ';

  @override
  String get rulesLink => 'правила';

  @override
  String get editorsChoice => 'Выбор редакции';

  @override
  String get offlineBanner =>
      'Нет сети — показаны сохранённые новости. Потяните вниз, чтобы обновить.';

  @override
  String get topToday => 'Главное сегодня';

  @override
  String get topNews => 'Главное';

  @override
  String get latestNews => 'Последние новости';

  @override
  String get noMaterials => 'Пока нет материалов';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsIntro =>
      'Выберите рубрики, по которым хотите получать push-уведомления.';

  @override
  String get notificationsEnabled => 'Уведомления включены';

  @override
  String get notificationsDeniedIos =>
      'Уведомления запрещены. Разрешите их в Настройках iPhone → Chrysotile News.';

  @override
  String get notificationsNoApns =>
      'Не удалось подключиться к серверу уведомлений Apple. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get notificationsUnavailable => 'Уведомления сейчас недоступны.';

  @override
  String get enableNotifications => 'Включить уведомления';

  @override
  String get signInWithApple => 'Войти через Apple';

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get orWithEmail => 'или по почте';

  @override
  String get socialLoginFailed =>
      'Не удалось войти. Попробуйте ещё раз или войдите по почте.';

  @override
  String get deleteAccountWarningSocial =>
      'Профиль и аватар будут удалены без возможности восстановления, вход через Apple или Google для этого приложения будет отключён. Комментарии останутся как от «Удалённого пользователя».';

  @override
  String get navVideo => 'Видео';

  @override
  String get videoTitle => 'Видео';

  @override
  String get videoLoadFailed => 'Не удалось загрузить видео.';

  @override
  String get videoEmpty => 'Пока нет видео.';
}
