import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kk.dart';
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
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @send.
  ///
  /// In ru, this message translates to:
  /// **'Отправить'**
  String get send;

  /// No description provided for @login.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get login;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In ru, this message translates to:
  /// **'Закрыть'**
  String get close;

  /// No description provided for @create.
  ///
  /// In ru, this message translates to:
  /// **'Создать'**
  String get create;

  /// No description provided for @rename.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать'**
  String get rename;

  /// No description provided for @edit.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать'**
  String get edit;

  /// No description provided for @all.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get all;

  /// No description provided for @clear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get clear;

  /// No description provided for @discard.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get discard;

  /// No description provided for @news.
  ///
  /// In ru, this message translates to:
  /// **'Новости'**
  String get news;

  /// No description provided for @newsItemFallback.
  ///
  /// In ru, this message translates to:
  /// **'Новость'**
  String get newsItemFallback;

  /// No description provided for @dateFallback.
  ///
  /// In ru, this message translates to:
  /// **'Дата'**
  String get dateFallback;

  /// No description provided for @loadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить данные'**
  String get loadFailed;

  /// No description provided for @comingSoon.
  ///
  /// In ru, this message translates to:
  /// **'Раздел скоро появится.'**
  String get comingSoon;

  /// No description provided for @navHome.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get navHome;

  /// No description provided for @navBookmarks.
  ///
  /// In ru, this message translates to:
  /// **'Закладки'**
  String get navBookmarks;

  /// No description provided for @navMore.
  ///
  /// In ru, this message translates to:
  /// **'Ещё'**
  String get navMore;

  /// No description provided for @textSizeSmall.
  ///
  /// In ru, this message translates to:
  /// **'Маленький'**
  String get textSizeSmall;

  /// No description provided for @textSizeMedium.
  ///
  /// In ru, this message translates to:
  /// **'Средний'**
  String get textSizeMedium;

  /// No description provided for @textSizeLarge.
  ///
  /// In ru, this message translates to:
  /// **'Большой'**
  String get textSizeLarge;

  /// No description provided for @pushChannelName.
  ///
  /// In ru, this message translates to:
  /// **'Новости'**
  String get pushChannelName;

  /// No description provided for @pushChannelDescription.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления о новых публикациях'**
  String get pushChannelDescription;

  /// No description provided for @errGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Что-то пошло не так. Попробуйте ещё раз.'**
  String get errGeneric;

  /// No description provided for @errBadCredentials.
  ///
  /// In ru, this message translates to:
  /// **'Неверный email или пароль.'**
  String get errBadCredentials;

  /// No description provided for @errLoginLocked.
  ///
  /// In ru, this message translates to:
  /// **'Вход временно ограничен из-за неудачных попыток. Попробуйте через несколько минут.'**
  String get errLoginLocked;

  /// No description provided for @errTimeout.
  ///
  /// In ru, this message translates to:
  /// **'Сервер долго не отвечает. Попробуйте ещё раз.'**
  String get errTimeout;

  /// No description provided for @errNoConnection.
  ///
  /// In ru, this message translates to:
  /// **'Нет соединения с сервером. Проверьте интернет.'**
  String get errNoConnection;

  /// No description provided for @errTls.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось установить защищённое соединение.'**
  String get errTls;

  /// No description provided for @errCancelled.
  ///
  /// In ru, this message translates to:
  /// **'Запрос отменён.'**
  String get errCancelled;

  /// No description provided for @errTooManyRequests.
  ///
  /// In ru, this message translates to:
  /// **'Слишком много запросов. Попробуйте через несколько минут.'**
  String get errTooManyRequests;

  /// No description provided for @errServerUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Сервер временно недоступен. Попробуйте позже.'**
  String get errServerUnavailable;

  /// No description provided for @errRequestFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выполнить запрос (код {code}).'**
  String errRequestFailed(int code);

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход'**
  String get loginTitle;

  /// No description provided for @loginIntro.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы комментировать и пользоваться профилем.'**
  String get loginIntro;

  /// No description provided for @emailInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Введите корректный email'**
  String get emailInvalid;

  /// No description provided for @passwordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get passwordLabel;

  /// No description provided for @passwordMin.
  ///
  /// In ru, this message translates to:
  /// **'Минимум 8 символов'**
  String get passwordMin;

  /// No description provided for @createAccount.
  ///
  /// In ru, this message translates to:
  /// **'Создать аккаунт'**
  String get createAccount;

  /// No description provided for @acceptTermsRequired.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы продолжить, примите условия использования и политику конфиденциальности.'**
  String get acceptTermsRequired;

  /// No description provided for @registerTitle.
  ///
  /// In ru, this message translates to:
  /// **'Регистрация'**
  String get registerTitle;

  /// No description provided for @registerIntro.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы комментировать новости.'**
  String get registerIntro;

  /// No description provided for @addProfilePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото профиля'**
  String get addProfilePhoto;

  /// No description provided for @addPhotoOptional.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото (необязательно)'**
  String get addPhotoOptional;

  /// No description provided for @changePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Сменить фото'**
  String get changePhoto;

  /// No description provided for @firstNameRequiredLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя *'**
  String get firstNameRequiredLabel;

  /// No description provided for @firstNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Укажите имя'**
  String get firstNameRequired;

  /// No description provided for @firstNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Фамилия'**
  String get lastNameLabel;

  /// No description provided for @passwordRequiredLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль *'**
  String get passwordRequiredLabel;

  /// No description provided for @passwordHelper.
  ///
  /// In ru, this message translates to:
  /// **'Не меньше 8 символов'**
  String get passwordHelper;

  /// No description provided for @showPassword.
  ///
  /// In ru, this message translates to:
  /// **'Показать пароль'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть пароль'**
  String get hidePassword;

  /// No description provided for @acceptPrefix.
  ///
  /// In ru, this message translates to:
  /// **'Принимаю '**
  String get acceptPrefix;

  /// No description provided for @acceptAnd.
  ///
  /// In ru, this message translates to:
  /// **' и '**
  String get acceptAnd;

  /// No description provided for @termsLink.
  ///
  /// In ru, this message translates to:
  /// **'Условия использования'**
  String get termsLink;

  /// No description provided for @privacyLink.
  ///
  /// In ru, this message translates to:
  /// **'Политику конфиденциальности'**
  String get privacyLink;

  /// No description provided for @termsOfUse.
  ///
  /// In ru, this message translates to:
  /// **'Условия использования'**
  String get termsOfUse;

  /// No description provided for @privacyPolicy.
  ///
  /// In ru, this message translates to:
  /// **'Политика конфиденциальности'**
  String get privacyPolicy;

  /// No description provided for @materialsRules.
  ///
  /// In ru, this message translates to:
  /// **'Правила использования материалов'**
  String get materialsRules;

  /// No description provided for @registerButton.
  ///
  /// In ru, this message translates to:
  /// **'Зарегистрироваться'**
  String get registerButton;

  /// No description provided for @searchTitle.
  ///
  /// In ru, this message translates to:
  /// **'Поиск'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск новостей...'**
  String get searchHint;

  /// No description provided for @searchPopular.
  ///
  /// In ru, this message translates to:
  /// **'Популярные запросы'**
  String get searchPopular;

  /// No description provided for @searchRecent.
  ///
  /// In ru, this message translates to:
  /// **'Недавние'**
  String get searchRecent;

  /// No description provided for @searchHistoryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'История пуста'**
  String get searchHistoryEmpty;

  /// No description provided for @searchResults.
  ///
  /// In ru, this message translates to:
  /// **'Результаты'**
  String get searchResults;

  /// No description provided for @searchMinChars.
  ///
  /// In ru, this message translates to:
  /// **'Введите минимум 2 символа'**
  String get searchMinChars;

  /// No description provided for @searchNothingFound.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get searchNothingFound;

  /// No description provided for @saveToNotes.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить в заметки'**
  String get saveToNotes;

  /// No description provided for @toNotes.
  ///
  /// In ru, this message translates to:
  /// **'В заметки'**
  String get toNotes;

  /// No description provided for @noFolder.
  ///
  /// In ru, this message translates to:
  /// **'Без папки'**
  String get noFolder;

  /// No description provided for @readLaterFolder.
  ///
  /// In ru, this message translates to:
  /// **'Читать позже'**
  String get readLaterFolder;

  /// No description provided for @myNotes.
  ///
  /// In ru, this message translates to:
  /// **'Мои заметки'**
  String get myNotes;

  /// No description provided for @notesStatLabel.
  ///
  /// In ru, this message translates to:
  /// **'Заметок'**
  String get notesStatLabel;

  /// No description provided for @recentNotes.
  ///
  /// In ru, this message translates to:
  /// **'Недавние заметки'**
  String get recentNotes;

  /// No description provided for @notesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет заметок. Сохраняйте новости закладкой на карточке.'**
  String get notesEmpty;

  /// No description provided for @folders.
  ///
  /// In ru, this message translates to:
  /// **'Папки'**
  String get folders;

  /// No description provided for @newFolderShort.
  ///
  /// In ru, this message translates to:
  /// **'Новая'**
  String get newFolderShort;

  /// No description provided for @foldersHint.
  ///
  /// In ru, this message translates to:
  /// **'Создайте папку и раскладывайте заметки как удобно.'**
  String get foldersHint;

  /// No description provided for @allNotes.
  ///
  /// In ru, this message translates to:
  /// **'Все заметки'**
  String get allNotes;

  /// No description provided for @newFolder.
  ///
  /// In ru, this message translates to:
  /// **'Новая папка'**
  String get newFolder;

  /// No description provided for @folderNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Название папки'**
  String get folderNameHint;

  /// No description provided for @renameFolder.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать папку'**
  String get renameFolder;

  /// No description provided for @noteActions.
  ///
  /// In ru, this message translates to:
  /// **'Действия с заметкой'**
  String get noteActions;

  /// No description provided for @removeFromNotes.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из заметок'**
  String get removeFromNotes;

  /// No description provided for @folderEmpty.
  ///
  /// In ru, this message translates to:
  /// **'В этой папке пока пусто'**
  String get folderEmpty;

  /// No description provided for @notesCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} заметка} few{{count} заметки} many{{count} заметок} other{{count} заметки}}'**
  String notesCount(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @settingTextSize.
  ///
  /// In ru, this message translates to:
  /// **'Размер текста в новостях'**
  String get settingTextSize;

  /// No description provided for @settingFont.
  ///
  /// In ru, this message translates to:
  /// **'Шрифт'**
  String get settingFont;

  /// No description provided for @settingBodyFont.
  ///
  /// In ru, this message translates to:
  /// **'Шрифт текста статей'**
  String get settingBodyFont;

  /// No description provided for @settingTheme.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get settingTheme;

  /// No description provided for @settingLanguage.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In ru, this message translates to:
  /// **'Как в телефоне'**
  String get languageSystem;

  /// No description provided for @settingPush.
  ///
  /// In ru, this message translates to:
  /// **'Push-уведомления'**
  String get settingPush;

  /// No description provided for @settingPushTopics.
  ///
  /// In ru, this message translates to:
  /// **'Рубрики, о которых присылать уведомления'**
  String get settingPushTopics;

  /// No description provided for @themeAuto.
  ///
  /// In ru, this message translates to:
  /// **'Авто'**
  String get themeAuto;

  /// No description provided for @themeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDark;

  /// No description provided for @bodyFontApp.
  ///
  /// In ru, this message translates to:
  /// **'Как в приложении'**
  String get bodyFontApp;

  /// No description provided for @bodyFontSerif.
  ///
  /// In ru, this message translates to:
  /// **'PT Serif (с засечками)'**
  String get bodyFontSerif;

  /// No description provided for @pushDeniedSystem.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления запрещены в настройках телефона. Разрешите их для Chrysotile News.'**
  String get pushDeniedSystem;

  /// No description provided for @pushEnableFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось включить уведомления. Попробуйте ещё раз.'**
  String get pushEnableFailed;

  /// No description provided for @clearCache.
  ///
  /// In ru, this message translates to:
  /// **'Очистить кэш приложения'**
  String get clearCache;

  /// No description provided for @cacheSizeMb.
  ///
  /// In ru, this message translates to:
  /// **'~{size} МБ'**
  String cacheSizeMb(int size);

  /// No description provided for @cacheCleared.
  ///
  /// In ru, this message translates to:
  /// **'Кэш очищен'**
  String get cacheCleared;

  /// No description provided for @topicMain.
  ///
  /// In ru, this message translates to:
  /// **'Главное'**
  String get topicMain;

  /// No description provided for @topicCountry.
  ///
  /// In ru, this message translates to:
  /// **'В стране'**
  String get topicCountry;

  /// No description provided for @topicRegion.
  ///
  /// In ru, this message translates to:
  /// **'В регионе'**
  String get topicRegion;

  /// No description provided for @topicPeople.
  ///
  /// In ru, this message translates to:
  /// **'Люди'**
  String get topicPeople;

  /// No description provided for @topicSociety.
  ///
  /// In ru, this message translates to:
  /// **'Общество'**
  String get topicSociety;

  /// No description provided for @topicSpecial.
  ///
  /// In ru, this message translates to:
  /// **'Спецпроекты'**
  String get topicSpecial;

  /// No description provided for @moreTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ещё'**
  String get moreTitle;

  /// No description provided for @appSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки приложения'**
  String get appSettings;

  /// No description provided for @editProfile.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать профиль'**
  String get editProfile;

  /// No description provided for @blockedUsers.
  ///
  /// In ru, this message translates to:
  /// **'Заблокированные пользователи'**
  String get blockedUsers;

  /// No description provided for @deleteAccount.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт'**
  String get deleteAccount;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @feedback.
  ///
  /// In ru, this message translates to:
  /// **'Обратная связь'**
  String get feedback;

  /// No description provided for @guest.
  ///
  /// In ru, this message translates to:
  /// **'Гость'**
  String get guest;

  /// No description provided for @loginToComment.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы комментировать'**
  String get loginToComment;

  /// No description provided for @editorialAndAds.
  ///
  /// In ru, this message translates to:
  /// **'Редакция и реклама'**
  String get editorialAndAds;

  /// No description provided for @call.
  ///
  /// In ru, this message translates to:
  /// **'Позвонить'**
  String get call;

  /// No description provided for @rateUp.
  ///
  /// In ru, this message translates to:
  /// **'вырос'**
  String get rateUp;

  /// No description provided for @rateDown.
  ///
  /// In ru, this message translates to:
  /// **'снизился'**
  String get rateDown;

  /// No description provided for @ratesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Курсы Нацбанка РК на {date}'**
  String ratesTitle(String date);

  /// No description provided for @versionLine.
  ///
  /// In ru, this message translates to:
  /// **'{site} · версия {version}'**
  String versionLine(String site, String version);

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Удалить аккаунт?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In ru, this message translates to:
  /// **'Профиль, аватар и доступ по этому email будут удалены без возможности восстановления. Комментарии останутся как от «Удалённого пользователя».'**
  String get deleteAccountWarning;

  /// No description provided for @enterPasswordToConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Введите пароль для подтверждения'**
  String get enterPasswordToConfirm;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось удалить аккаунт'**
  String get deleteAccountFailed;

  /// No description provided for @accountDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Аккаунт удалён'**
  String get accountDeleted;

  /// No description provided for @blockedEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Вы никого не блокировали.\nЗаблокировать автора можно в меню «⋮» у его комментария.'**
  String get blockedEmpty;

  /// No description provided for @userFallback.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь'**
  String get userFallback;

  /// No description provided for @userUnblocked.
  ///
  /// In ru, this message translates to:
  /// **'{name} разблокирован'**
  String userUnblocked(String name);

  /// No description provided for @unblock.
  ///
  /// In ru, this message translates to:
  /// **'Разблокировать'**
  String get unblock;

  /// No description provided for @profileSaved.
  ///
  /// In ru, this message translates to:
  /// **'Профиль сохранён'**
  String get profileSaved;

  /// No description provided for @nameOrSurnameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Укажите имя или фамилию'**
  String get nameOrSurnameRequired;

  /// No description provided for @reportReasonAbuse.
  ///
  /// In ru, this message translates to:
  /// **'Оскорбления или травля'**
  String get reportReasonAbuse;

  /// No description provided for @reportReasonSpam.
  ///
  /// In ru, this message translates to:
  /// **'Спам или реклама'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonFalse.
  ///
  /// In ru, this message translates to:
  /// **'Недостоверная информация'**
  String get reportReasonFalse;

  /// No description provided for @reportReasonOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get reportReasonOther;

  /// No description provided for @commentSentForReview.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий отправлен — он появится после проверки редакцией'**
  String get commentSentForReview;

  /// No description provided for @commentSendFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось отправить комментарий'**
  String get commentSendFailed;

  /// No description provided for @loginToRate.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы оценивать комментарии'**
  String get loginToRate;

  /// No description provided for @rateSaveFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить оценку'**
  String get rateSaveFailed;

  /// No description provided for @commentEdited.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий изменён'**
  String get commentEdited;

  /// No description provided for @commentEditFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось изменить комментарий'**
  String get commentEditFailed;

  /// No description provided for @deleteCommentQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Удалить комментарий?'**
  String get deleteCommentQuestion;

  /// No description provided for @cannotUndo.
  ///
  /// In ru, this message translates to:
  /// **'Это действие нельзя отменить.'**
  String get cannotUndo;

  /// No description provided for @commentDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий удалён'**
  String get commentDeleted;

  /// No description provided for @commentDeleteFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось удалить комментарий'**
  String get commentDeleteFailed;

  /// No description provided for @reportSent.
  ///
  /// In ru, this message translates to:
  /// **'Жалоба отправлена, редакция рассмотрит её в течение 24 часов'**
  String get reportSent;

  /// No description provided for @reportSendFailed.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий скрыт, но жалобу отправить не удалось. Попробуйте позже или напишите в «Обратную связь».'**
  String get reportSendFailed;

  /// No description provided for @blockUserQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать {name}?'**
  String blockUserQuestion(String name);

  /// No description provided for @blockUserExplain.
  ///
  /// In ru, this message translates to:
  /// **'Вы больше не увидите комментарии этого пользователя. Редакция получит уведомление и проверит его комментарии. Разблокировать можно в «Ещё» → «Заблокированные пользователи».'**
  String get blockUserExplain;

  /// No description provided for @block.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать'**
  String get block;

  /// No description provided for @userBlocked.
  ///
  /// In ru, this message translates to:
  /// **'Пользователь заблокирован'**
  String get userBlocked;

  /// No description provided for @comments.
  ///
  /// In ru, this message translates to:
  /// **'Комментарии'**
  String get comments;

  /// No description provided for @loginToLeaveComment.
  ///
  /// In ru, this message translates to:
  /// **'Чтобы оставить комментарий, войдите в аккаунт.'**
  String get loginToLeaveComment;

  /// No description provided for @replyTo.
  ///
  /// In ru, this message translates to:
  /// **'Ответ для {name}'**
  String replyTo(String name);

  /// No description provided for @cancelReply.
  ///
  /// In ru, this message translates to:
  /// **'Отменить ответ'**
  String get cancelReply;

  /// No description provided for @yourComment.
  ///
  /// In ru, this message translates to:
  /// **'Ваш комментарий…'**
  String get yourComment;

  /// No description provided for @yourReply.
  ///
  /// In ru, this message translates to:
  /// **'Ваш ответ…'**
  String get yourReply;

  /// No description provided for @commentsLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить комментарии'**
  String get commentsLoadFailed;

  /// No description provided for @noComments.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет комментариев'**
  String get noComments;

  /// No description provided for @actions.
  ///
  /// In ru, this message translates to:
  /// **'Действия'**
  String get actions;

  /// No description provided for @report.
  ///
  /// In ru, this message translates to:
  /// **'Пожаловаться'**
  String get report;

  /// No description provided for @blockUser.
  ///
  /// In ru, this message translates to:
  /// **'Заблокировать пользователя'**
  String get blockUser;

  /// No description provided for @pendingReview.
  ///
  /// In ru, this message translates to:
  /// **'На проверке у редакции'**
  String get pendingReview;

  /// No description provided for @like.
  ///
  /// In ru, this message translates to:
  /// **'Нравится'**
  String get like;

  /// No description provided for @dislike.
  ///
  /// In ru, this message translates to:
  /// **'Не нравится'**
  String get dislike;

  /// No description provided for @reply.
  ///
  /// In ru, this message translates to:
  /// **'Ответить'**
  String get reply;

  /// No description provided for @editComment.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать комментарий'**
  String get editComment;

  /// No description provided for @reportComment.
  ///
  /// In ru, this message translates to:
  /// **'Пожаловаться на комментарий'**
  String get reportComment;

  /// No description provided for @reportDetailsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий (необязательно)'**
  String get reportDetailsLabel;

  /// No description provided for @reportExplain.
  ///
  /// In ru, this message translates to:
  /// **'Комментарий будет скрыт у вас. Редакция рассмотрит жалобу в течение 24 часов.'**
  String get reportExplain;

  /// No description provided for @categoriesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Рубрики'**
  String get categoriesTitle;

  /// No description provided for @categoriesEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Рубрики пока пусты'**
  String get categoriesEmpty;

  /// No description provided for @materialsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} материал} few{{count} материала} many{{count} материалов} other{{count} материала}}'**
  String materialsCount(int count);

  /// No description provided for @categoryEmpty.
  ///
  /// In ru, this message translates to:
  /// **'В этой рубрике пока нет материалов'**
  String get categoryEmpty;

  /// No description provided for @documentLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить документ.'**
  String get documentLoadFailed;

  /// No description provided for @textSize.
  ///
  /// In ru, this message translates to:
  /// **'Размер текста'**
  String get textSize;

  /// No description provided for @readingMinutes.
  ///
  /// In ru, this message translates to:
  /// **'~{min} мин'**
  String readingMinutes(int min);

  /// No description provided for @viewsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, one{{count} просмотр} few{{count} просмотра} many{{count} просмотров} other{{count} просмотра}}'**
  String viewsCount(int count);

  /// No description provided for @viewsShort.
  ///
  /// In ru, this message translates to:
  /// **'{count} просм.'**
  String viewsShort(int count);

  /// No description provided for @readAlso.
  ///
  /// In ru, this message translates to:
  /// **'Читайте также'**
  String get readAlso;

  /// No description provided for @share.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться'**
  String get share;

  /// No description provided for @removeFromBookmarks.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из закладок'**
  String get removeFromBookmarks;

  /// No description provided for @addToBookmarks.
  ///
  /// In ru, this message translates to:
  /// **'В закладки'**
  String get addToBookmarks;

  /// No description provided for @badgeNew.
  ///
  /// In ru, this message translates to:
  /// **'Новое'**
  String get badgeNew;

  /// No description provided for @consentRequired.
  ///
  /// In ru, this message translates to:
  /// **'Нужно согласие на обработку данных.'**
  String get consentRequired;

  /// No description provided for @messageSent.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение отправлено'**
  String get messageSent;

  /// No description provided for @writeToUs.
  ///
  /// In ru, this message translates to:
  /// **'Напишите нам'**
  String get writeToUs;

  /// No description provided for @phoneLabel.
  ///
  /// In ru, this message translates to:
  /// **'Телефон'**
  String get phoneLabel;

  /// No description provided for @phoneRequired.
  ///
  /// In ru, this message translates to:
  /// **'Укажите телефон'**
  String get phoneRequired;

  /// No description provided for @emailInvalidFeedback.
  ///
  /// In ru, this message translates to:
  /// **'Укажите корректный email'**
  String get emailInvalidFeedback;

  /// No description provided for @messageLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сообщение'**
  String get messageLabel;

  /// No description provided for @messageRequired.
  ///
  /// In ru, this message translates to:
  /// **'Напишите сообщение'**
  String get messageRequired;

  /// No description provided for @consentText.
  ///
  /// In ru, this message translates to:
  /// **'Я подтверждаю согласие на обработку данных и принимаю '**
  String get consentText;

  /// No description provided for @rulesLink.
  ///
  /// In ru, this message translates to:
  /// **'правила'**
  String get rulesLink;

  /// No description provided for @editorsChoice.
  ///
  /// In ru, this message translates to:
  /// **'Выбор редакции'**
  String get editorsChoice;

  /// No description provided for @offlineBanner.
  ///
  /// In ru, this message translates to:
  /// **'Нет сети — показаны сохранённые новости. Потяните вниз, чтобы обновить.'**
  String get offlineBanner;

  /// No description provided for @topToday.
  ///
  /// In ru, this message translates to:
  /// **'Главное сегодня'**
  String get topToday;

  /// No description provided for @topNews.
  ///
  /// In ru, this message translates to:
  /// **'Главное'**
  String get topNews;

  /// No description provided for @latestNews.
  ///
  /// In ru, this message translates to:
  /// **'Последние новости'**
  String get latestNews;

  /// No description provided for @noMaterials.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет материалов'**
  String get noMaterials;

  /// No description provided for @notificationsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notificationsTitle;

  /// No description provided for @notificationsIntro.
  ///
  /// In ru, this message translates to:
  /// **'Выберите рубрики, по которым хотите получать push-уведомления.'**
  String get notificationsIntro;

  /// No description provided for @notificationsEnabled.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления включены'**
  String get notificationsEnabled;

  /// No description provided for @notificationsDeniedIos.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления запрещены. Разрешите их в Настройках iPhone → Chrysotile News.'**
  String get notificationsDeniedIos;

  /// No description provided for @notificationsNoApns.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось подключиться к серверу уведомлений Apple. Проверьте интернет и попробуйте ещё раз.'**
  String get notificationsNoApns;

  /// No description provided for @notificationsUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления сейчас недоступны.'**
  String get notificationsUnavailable;

  /// No description provided for @enableNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Включить уведомления'**
  String get enableNotifications;

  /// No description provided for @signInWithApple.
  ///
  /// In ru, this message translates to:
  /// **'Войти через Apple'**
  String get signInWithApple;

  /// No description provided for @signInWithGoogle.
  ///
  /// In ru, this message translates to:
  /// **'Войти через Google'**
  String get signInWithGoogle;

  /// No description provided for @orWithEmail.
  ///
  /// In ru, this message translates to:
  /// **'или по почте'**
  String get orWithEmail;

  /// No description provided for @socialLoginFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось войти. Попробуйте ещё раз или войдите по почте.'**
  String get socialLoginFailed;

  /// No description provided for @deleteAccountWarningSocial.
  ///
  /// In ru, this message translates to:
  /// **'Профиль и аватар будут удалены без возможности восстановления, вход через Apple или Google для этого приложения будет отключён. Комментарии останутся как от «Удалённого пользователя».'**
  String get deleteAccountWarningSocial;

  /// No description provided for @navVideo.
  ///
  /// In ru, this message translates to:
  /// **'Видео'**
  String get navVideo;

  /// No description provided for @videoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Видео'**
  String get videoTitle;

  /// No description provided for @videoLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить видео.'**
  String get videoLoadFailed;

  /// No description provided for @videoEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет видео.'**
  String get videoEmpty;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'kk':
      return AppLocalizationsKk();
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
