// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class AppLocalizationsKk extends AppLocalizations {
  AppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get cancel => 'Бас тарту';

  @override
  String get save => 'Сақтау';

  @override
  String get delete => 'Жою';

  @override
  String get send => 'Жіберу';

  @override
  String get login => 'Кіру';

  @override
  String get retry => 'Қайталау';

  @override
  String get close => 'Жабу';

  @override
  String get create => 'Құру';

  @override
  String get rename => 'Атын өзгерту';

  @override
  String get edit => 'Өңдеу';

  @override
  String get all => 'Барлығы';

  @override
  String get clear => 'Тазалау';

  @override
  String get discard => 'Бас тарту';

  @override
  String get news => 'Жаңалықтар';

  @override
  String get newsItemFallback => 'Жаңалық';

  @override
  String get dateFallback => 'Күні';

  @override
  String get loadFailed => 'Деректерді жүктеу мүмкін болмады';

  @override
  String get comingSoon => 'Бұл бөлім жақында қосылады.';

  @override
  String get navHome => 'Басты бет';

  @override
  String get navBookmarks => 'Сақталған';

  @override
  String get navMore => 'Тағы';

  @override
  String get textSizeSmall => 'Кіші';

  @override
  String get textSizeMedium => 'Орташа';

  @override
  String get textSizeLarge => 'Үлкен';

  @override
  String get pushChannelName => 'Жаңалықтар';

  @override
  String get pushChannelDescription => 'Жаңа жарияланымдар туралы хабарламалар';

  @override
  String get errGeneric => 'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get errBadCredentials => 'Email немесе құпиясөз қате.';

  @override
  String get errLoginLocked =>
      'Сәтсіз әрекеттерге байланысты кіру уақытша шектелді. Бірнеше минуттан кейін қайталап көріңіз.';

  @override
  String get errTimeout => 'Сервер ұзақ жауап бермей тұр. Қайталап көріңіз.';

  @override
  String get errNoConnection =>
      'Сервермен байланыс жоқ. Интернетті тексеріңіз.';

  @override
  String get errTls => 'Қорғалған байланыс орнату мүмкін болмады.';

  @override
  String get errCancelled => 'Сұрау тоқтатылды.';

  @override
  String get errTooManyRequests =>
      'Сұраулар тым көп. Бірнеше минуттан кейін қайталап көріңіз.';

  @override
  String get errServerUnavailable =>
      'Сервер уақытша қолжетімсіз. Кейінірек қайталап көріңіз.';

  @override
  String errRequestFailed(int code) {
    return 'Сұрауды орындау мүмкін болмады (код $code).';
  }

  @override
  String get loginTitle => 'Кіру';

  @override
  String get loginIntro =>
      'Пікір қалдыру және профильді пайдалану үшін кіріңіз.';

  @override
  String get emailInvalid => 'Дұрыс email енгізіңіз';

  @override
  String get passwordLabel => 'Құпиясөз';

  @override
  String get passwordMin => 'Кемінде 8 таңба';

  @override
  String get createAccount => 'Аккаунт құру';

  @override
  String get acceptTermsRequired =>
      'Жалғастыру үшін пайдалану шарттары мен құпиялылық саясатын қабылдаңыз.';

  @override
  String get registerTitle => 'Тіркелу';

  @override
  String get registerIntro => 'Жаңалықтарға пікір қалдыру үшін.';

  @override
  String get addProfilePhoto => 'Профиль фотосын қосу';

  @override
  String get addPhotoOptional => 'Фото қосу (міндетті емес)';

  @override
  String get changePhoto => 'Фотоны ауыстыру';

  @override
  String get firstNameRequiredLabel => 'Аты *';

  @override
  String get firstNameRequired => 'Атыңызды жазыңыз';

  @override
  String get firstNameLabel => 'Аты';

  @override
  String get lastNameLabel => 'Тегі';

  @override
  String get passwordRequiredLabel => 'Құпиясөз *';

  @override
  String get passwordHelper => 'Кемінде 8 таңба';

  @override
  String get showPassword => 'Құпиясөзді көрсету';

  @override
  String get hidePassword => 'Құпиясөзді жасыру';

  @override
  String get acceptPrefix => 'Қабылдаймын: ';

  @override
  String get acceptAnd => ' және ';

  @override
  String get termsLink => 'Пайдалану шарттары';

  @override
  String get privacyLink => 'Құпиялылық саясаты';

  @override
  String get termsOfUse => 'Пайдалану шарттары';

  @override
  String get privacyPolicy => 'Құпиялылық саясаты';

  @override
  String get materialsRules => 'Материалдарды пайдалану ережелері';

  @override
  String get registerButton => 'Тіркелу';

  @override
  String get searchTitle => 'Іздеу';

  @override
  String get searchHint => 'Жаңалықтарды іздеу...';

  @override
  String get searchPopular => 'Танымал сұраулар';

  @override
  String get searchRecent => 'Соңғылары';

  @override
  String get searchHistoryEmpty => 'Тарих бос';

  @override
  String get searchResults => 'Нәтижелер';

  @override
  String get searchMinChars => 'Кемінде 2 таңба енгізіңіз';

  @override
  String get searchNothingFound => 'Ештеңе табылмады';

  @override
  String get saveToNotes => 'Жазбаларға сақтау';

  @override
  String get toNotes => 'Жазбаларға';

  @override
  String get noFolder => 'Папкасыз';

  @override
  String get readLaterFolder => 'Кейін оқу';

  @override
  String get myNotes => 'Менің жазбаларым';

  @override
  String get notesStatLabel => 'Жазба';

  @override
  String get recentNotes => 'Соңғы жазбалар';

  @override
  String get notesEmpty =>
      'Әзірге жазба жоқ. Жаңалықтарды карточкадағы бетбелгі арқылы сақтаңыз.';

  @override
  String get folders => 'Папкалар';

  @override
  String get newFolderShort => 'Жаңа';

  @override
  String get foldersHint =>
      'Папка құрып, жазбаларды ыңғайыңызша орналастырыңыз.';

  @override
  String get allNotes => 'Барлық жазбалар';

  @override
  String get newFolder => 'Жаңа папка';

  @override
  String get folderNameHint => 'Папка атауы';

  @override
  String get renameFolder => 'Папканың атын өзгерту';

  @override
  String get noteActions => 'Жазбамен әрекеттер';

  @override
  String get removeFromNotes => 'Жазбалардан алып тастау';

  @override
  String get folderEmpty => 'Бұл папка әзірге бос';

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жазба',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Баптаулар';

  @override
  String get settingTextSize => 'Жаңалықтардағы мәтін өлшемі';

  @override
  String get settingFont => 'Қаріп';

  @override
  String get settingBodyFont => 'Мақала мәтінінің қарпі';

  @override
  String get settingTheme => 'Көрініс';

  @override
  String get settingLanguage => 'Тіл';

  @override
  String get languageSystem => 'Телефондағыдай';

  @override
  String get settingPush => 'Push-хабарламалар';

  @override
  String get settingPushTopics => 'Хабарлама келетін айдарлар';

  @override
  String get themeAuto => 'Авто';

  @override
  String get themeLight => 'Ашық';

  @override
  String get themeDark => 'Қараңғы';

  @override
  String get bodyFontApp => 'Қосымшадағыдай';

  @override
  String get bodyFontSerif => 'PT Serif (серифті)';

  @override
  String get pushDeniedSystem =>
      'Хабарламаларға телефон баптауларында тыйым салынған. Chrysotile News үшін рұқсат етіңіз.';

  @override
  String get pushEnableFailed =>
      'Хабарламаларды қосу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get clearCache => 'Қосымша кэшін тазалау';

  @override
  String cacheSizeMb(int size) {
    return '~$size МБ';
  }

  @override
  String get cacheCleared => 'Кэш тазаланды';

  @override
  String get topicMain => 'Басты';

  @override
  String get topicCountry => 'Елде';

  @override
  String get topicRegion => 'Өңірде';

  @override
  String get topicPeople => 'Адамдар';

  @override
  String get topicSociety => 'Қоғам';

  @override
  String get topicSpecial => 'Арнайы жобалар';

  @override
  String get moreTitle => 'Тағы';

  @override
  String get appSettings => 'Қосымша баптаулары';

  @override
  String get editProfile => 'Профильді өңдеу';

  @override
  String get blockedUsers => 'Бұғатталған пайдаланушылар';

  @override
  String get deleteAccount => 'Аккаунтты жою';

  @override
  String get logout => 'Шығу';

  @override
  String get feedback => 'Кері байланыс';

  @override
  String get guest => 'Қонақ';

  @override
  String get loginToComment => 'Пікір қалдыру үшін кіріңіз';

  @override
  String get editorialAndAds => 'Редакция және жарнама';

  @override
  String get call => 'Қоңырау шалу';

  @override
  String get rateUp => 'өсті';

  @override
  String get rateDown => 'төмендеді';

  @override
  String ratesTitle(String date) {
    return 'ҚР Ұлттық банкінің $date бағамдары';
  }

  @override
  String versionLine(String site, String version) {
    return '$site · нұсқа $version';
  }

  @override
  String get deleteAccountQuestion => 'Аккаунтты жою керек пе?';

  @override
  String get deleteAccountWarning =>
      'Профиль, аватар және осы email арқылы кіру қалпына келтіру мүмкіндігінсіз жойылады. Пікірлер «Жойылған пайдаланушы» атынан қалады.';

  @override
  String get enterPasswordToConfirm => 'Растау үшін құпиясөзді енгізіңіз';

  @override
  String get deleteAccountFailed => 'Аккаунтты жою мүмкін болмады';

  @override
  String get accountDeleted => 'Аккаунт жойылды';

  @override
  String get blockedEmpty =>
      'Сіз ешкімді бұғаттамадыңыз.\nАвторды оның пікіріндегі «⋮» мәзірі арқылы бұғаттауға болады.';

  @override
  String get userFallback => 'Пайдаланушы';

  @override
  String userUnblocked(String name) {
    return '$name бұғаттан шығарылды';
  }

  @override
  String get unblock => 'Бұғаттан шығару';

  @override
  String get profileSaved => 'Профиль сақталды';

  @override
  String get nameOrSurnameRequired => 'Атыңызды немесе тегіңізді жазыңыз';

  @override
  String get reportReasonAbuse => 'Қорлау немесе қудалау';

  @override
  String get reportReasonSpam => 'Спам немесе жарнама';

  @override
  String get reportReasonFalse => 'Жалған ақпарат';

  @override
  String get reportReasonOther => 'Басқа';

  @override
  String get commentSentForReview =>
      'Пікір жіберілді — редакция тексергеннен кейін пайда болады';

  @override
  String get commentSendFailed => 'Пікірді жіберу мүмкін болмады';

  @override
  String get loginToRate => 'Пікірлерді бағалау үшін кіріңіз';

  @override
  String get rateSaveFailed => 'Бағаны сақтау мүмкін болмады';

  @override
  String get commentEdited => 'Пікір өзгертілді';

  @override
  String get commentEditFailed => 'Пікірді өзгерту мүмкін болмады';

  @override
  String get deleteCommentQuestion => 'Пікірді жою керек пе?';

  @override
  String get cannotUndo => 'Бұл әрекетті болдырмау мүмкін емес.';

  @override
  String get commentDeleted => 'Пікір жойылды';

  @override
  String get commentDeleteFailed => 'Пікірді жою мүмкін болмады';

  @override
  String get reportSent =>
      'Шағым жіберілді, редакция оны 24 сағат ішінде қарайды';

  @override
  String get reportSendFailed =>
      'Пікір жасырылды, бірақ шағымды жіберу мүмкін болмады. Кейінірек қайталаңыз немесе «Кері байланыс» арқылы жазыңыз.';

  @override
  String blockUserQuestion(String name) {
    return '$name бұғатталсын ба?';
  }

  @override
  String get blockUserExplain =>
      'Бұл пайдаланушының пікірлерін енді көрмейсіз. Редакция хабарлама алып, оның пікірлерін тексереді. Бұғаттан шығаруға «Тағы» → «Бұғатталған пайдаланушылар» бөлімінде болады.';

  @override
  String get block => 'Бұғаттау';

  @override
  String get userBlocked => 'Пайдаланушы бұғатталды';

  @override
  String get comments => 'Пікірлер';

  @override
  String get loginToLeaveComment => 'Пікір қалдыру үшін аккаунтқа кіріңіз.';

  @override
  String replyTo(String name) {
    return '$name үшін жауап';
  }

  @override
  String get cancelReply => 'Жауаптан бас тарту';

  @override
  String get yourComment => 'Сіздің пікіріңіз…';

  @override
  String get yourReply => 'Сіздің жауабыңыз…';

  @override
  String get commentsLoadFailed => 'Пікірлерді жүктеу мүмкін болмады';

  @override
  String get noComments => 'Әзірге пікір жоқ';

  @override
  String get actions => 'Әрекеттер';

  @override
  String get report => 'Шағымдану';

  @override
  String get blockUser => 'Пайдаланушыны бұғаттау';

  @override
  String get pendingReview => 'Редакцияның тексеруінде';

  @override
  String get like => 'Ұнайды';

  @override
  String get dislike => 'Ұнамайды';

  @override
  String get reply => 'Жауап беру';

  @override
  String get editComment => 'Пікірді өңдеу';

  @override
  String get reportComment => 'Пікірге шағымдану';

  @override
  String get reportDetailsLabel => 'Түсініктеме (міндетті емес)';

  @override
  String get reportExplain =>
      'Пікір сізден жасырылады. Редакция шағымды 24 сағат ішінде қарайды.';

  @override
  String get categoriesTitle => 'Айдарлар';

  @override
  String get categoriesEmpty => 'Айдарлар әзірге бос';

  @override
  String materialsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count материал',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'Бұл айдарда әзірге материал жоқ';

  @override
  String get documentLoadFailed => 'Құжатты жүктеу мүмкін болмады.';

  @override
  String get textSize => 'Мәтін өлшемі';

  @override
  String readingMinutes(int min) {
    return '~$min мин';
  }

  @override
  String viewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count қаралым',
    );
    return '$_temp0';
  }

  @override
  String viewsShort(int count) {
    return '$count қаралым';
  }

  @override
  String get readAlso => 'Мұны да оқыңыз';

  @override
  String get share => 'Бөлісу';

  @override
  String get removeFromBookmarks => 'Бетбелгілерден алып тастау';

  @override
  String get addToBookmarks => 'Бетбелгіге қосу';

  @override
  String get badgeNew => 'Жаңа';

  @override
  String get consentRequired => 'Деректерді өңдеуге келісім қажет.';

  @override
  String get messageSent => 'Хабарлама жіберілді';

  @override
  String get writeToUs => 'Бізге жазыңыз';

  @override
  String get phoneLabel => 'Телефон';

  @override
  String get phoneRequired => 'Телефон нөмірін жазыңыз';

  @override
  String get emailInvalidFeedback => 'Дұрыс email енгізіңіз';

  @override
  String get messageLabel => 'Хабарлама';

  @override
  String get messageRequired => 'Хабарлама жазыңыз';

  @override
  String get consentText =>
      'Деректерді өңдеуге келісемін және мынаны қабылдаймын: ';

  @override
  String get rulesLink => 'ережелер';

  @override
  String get editorsChoice => 'Редакция таңдауы';

  @override
  String get offlineBanner =>
      'Желі жоқ — сақталған жаңалықтар көрсетілді. Жаңарту үшін төмен тартыңыз.';

  @override
  String get topToday => 'Бүгінгі басты жаңалықтар';

  @override
  String get topNews => 'Басты';

  @override
  String get latestNews => 'Соңғы жаңалықтар';

  @override
  String get noMaterials => 'Әзірге материал жоқ';

  @override
  String get notificationsTitle => 'Хабарламалар';

  @override
  String get notificationsIntro =>
      'Push-хабарлама алғыңыз келетін айдарларды таңдаңыз.';

  @override
  String get notificationsEnabled => 'Хабарламалар қосылды';

  @override
  String get notificationsDeniedIos =>
      'Хабарламаларға тыйым салынған. iPhone Баптаулары → Chrysotile News бөлімінде рұқсат етіңіз.';

  @override
  String get notificationsNoApns =>
      'Apple хабарлама серверіне қосылу мүмкін болмады. Интернетті тексеріп, қайталап көріңіз.';

  @override
  String get notificationsUnavailable => 'Хабарламалар қазір қолжетімсіз.';

  @override
  String get enableNotifications => 'Хабарламаларды қосу';

  @override
  String get signInWithApple => 'Apple арқылы кіру';

  @override
  String get signInWithGoogle => 'Google арқылы кіру';

  @override
  String get orWithEmail => 'немесе email арқылы';

  @override
  String get socialLoginFailed =>
      'Кіру мүмкін болмады. Қайталап көріңіз немесе email арқылы кіріңіз.';

  @override
  String get deleteAccountWarningSocial =>
      'Профиль мен аватар қалпына келтіру мүмкіндігінсіз жойылады, осы қосымша үшін Apple немесе Google арқылы кіру өшіріледі. Пікірлер «Жойылған пайдаланушы» атынан қалады.';

  @override
  String get navVideo => 'Бейне';

  @override
  String get videoTitle => 'Бейне';

  @override
  String get videoLoadFailed => 'Бейнені жүктеу мүмкін болмады.';

  @override
  String get videoEmpty => 'Әзірге бейне жоқ.';
}
