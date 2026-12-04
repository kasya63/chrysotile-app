// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get send => 'Send';

  @override
  String get login => 'Sign in';

  @override
  String get retry => 'Retry';

  @override
  String get close => 'Close';

  @override
  String get create => 'Create';

  @override
  String get rename => 'Rename';

  @override
  String get edit => 'Edit';

  @override
  String get all => 'All';

  @override
  String get clear => 'Clear';

  @override
  String get discard => 'Cancel';

  @override
  String get news => 'News';

  @override
  String get newsItemFallback => 'News';

  @override
  String get dateFallback => 'Date';

  @override
  String get loadFailed => 'Couldn\'t load data';

  @override
  String get comingSoon => 'This section is coming soon.';

  @override
  String get navHome => 'Home';

  @override
  String get navBookmarks => 'Bookmarks';

  @override
  String get navMore => 'More';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeMedium => 'Medium';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get pushChannelName => 'News';

  @override
  String get pushChannelDescription => 'Notifications about new stories';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get errBadCredentials => 'Wrong email or password.';

  @override
  String get errLoginLocked =>
      'Sign-in is temporarily limited after failed attempts. Try again in a few minutes.';

  @override
  String get errTimeout => 'The server is taking too long. Please try again.';

  @override
  String get errNoConnection =>
      'No connection to the server. Check your internet.';

  @override
  String get errTls => 'Couldn\'t establish a secure connection.';

  @override
  String get errCancelled => 'Request cancelled.';

  @override
  String get errTooManyRequests =>
      'Too many requests. Try again in a few minutes.';

  @override
  String get errServerUnavailable =>
      'The server is temporarily unavailable. Try again later.';

  @override
  String errRequestFailed(int code) {
    return 'Request failed (code $code).';
  }

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginIntro => 'Sign in to comment and use your profile.';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordMin => 'At least 8 characters';

  @override
  String get createAccount => 'Create account';

  @override
  String get acceptTermsRequired =>
      'To continue, accept the Terms of Use and the Privacy Policy.';

  @override
  String get registerTitle => 'Sign up';

  @override
  String get registerIntro => 'To comment on the news.';

  @override
  String get addProfilePhoto => 'Add profile photo';

  @override
  String get addPhotoOptional => 'Add photo (optional)';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get firstNameRequiredLabel => 'First name *';

  @override
  String get firstNameRequired => 'Enter your first name';

  @override
  String get firstNameLabel => 'First name';

  @override
  String get lastNameLabel => 'Last name';

  @override
  String get passwordRequiredLabel => 'Password *';

  @override
  String get passwordHelper => 'At least 8 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get acceptPrefix => 'I accept the ';

  @override
  String get acceptAnd => ' and the ';

  @override
  String get termsLink => 'Terms of Use';

  @override
  String get privacyLink => 'Privacy Policy';

  @override
  String get termsOfUse => 'Terms of Use';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get materialsRules => 'Rules for using materials';

  @override
  String get registerButton => 'Sign up';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search news...';

  @override
  String get searchPopular => 'Popular searches';

  @override
  String get searchRecent => 'Recent';

  @override
  String get searchHistoryEmpty => 'No history yet';

  @override
  String get searchResults => 'Results';

  @override
  String get searchMinChars => 'Enter at least 2 characters';

  @override
  String get searchNothingFound => 'Nothing found';

  @override
  String get saveToNotes => 'Save to notes';

  @override
  String get toNotes => 'To notes';

  @override
  String get noFolder => 'No folder';

  @override
  String get readLaterFolder => 'Read later';

  @override
  String get myNotes => 'My notes';

  @override
  String get notesStatLabel => 'Notes';

  @override
  String get recentNotes => 'Recent notes';

  @override
  String get notesEmpty =>
      'No notes yet. Save stories with the bookmark button on a card.';

  @override
  String get folders => 'Folders';

  @override
  String get newFolderShort => 'New';

  @override
  String get foldersHint =>
      'Create a folder and sort your notes the way you like.';

  @override
  String get allNotes => 'All notes';

  @override
  String get newFolder => 'New folder';

  @override
  String get folderNameHint => 'Folder name';

  @override
  String get renameFolder => 'Rename folder';

  @override
  String get noteActions => 'Note actions';

  @override
  String get removeFromNotes => 'Remove from notes';

  @override
  String get folderEmpty => 'This folder is empty';

  @override
  String notesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '$count note',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingTextSize => 'News text size';

  @override
  String get settingFont => 'Font';

  @override
  String get settingBodyFont => 'Article text font';

  @override
  String get settingTheme => 'Theme';

  @override
  String get settingLanguage => 'Language';

  @override
  String get languageSystem => 'Same as phone';

  @override
  String get settingPush => 'Push notifications';

  @override
  String get settingPushTopics => 'Sections to get notifications about';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get bodyFontApp => 'Same as app';

  @override
  String get bodyFontSerif => 'PT Serif (serif)';

  @override
  String get pushDeniedSystem =>
      'Notifications are turned off in phone settings. Allow them for Chrysotile News.';

  @override
  String get pushEnableFailed =>
      'Couldn\'t turn on notifications. Please try again.';

  @override
  String get clearCache => 'Clear app cache';

  @override
  String cacheSizeMb(int size) {
    return '~$size MB';
  }

  @override
  String get cacheCleared => 'Cache cleared';

  @override
  String get topicMain => 'Top stories';

  @override
  String get topicCountry => 'Kazakhstan';

  @override
  String get topicRegion => 'Region';

  @override
  String get topicPeople => 'People';

  @override
  String get topicSociety => 'Society';

  @override
  String get topicSpecial => 'Special projects';

  @override
  String get moreTitle => 'More';

  @override
  String get appSettings => 'App settings';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get blockedUsers => 'Blocked users';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get logout => 'Sign out';

  @override
  String get feedback => 'Feedback';

  @override
  String get guest => 'Guest';

  @override
  String get loginToComment => 'Sign in to comment';

  @override
  String get editorialAndAds => 'Editorial office and advertising';

  @override
  String get call => 'Call';

  @override
  String get rateUp => 'up';

  @override
  String get rateDown => 'down';

  @override
  String ratesTitle(String date) {
    return 'National Bank of Kazakhstan rates for $date';
  }

  @override
  String versionLine(String site, String version) {
    return '$site · version $version';
  }

  @override
  String get deleteAccountQuestion => 'Delete account?';

  @override
  String get deleteAccountWarning =>
      'Your profile, avatar and access with this email will be deleted permanently. Your comments will remain as posted by a “Deleted user”.';

  @override
  String get enterPasswordToConfirm => 'Enter your password to confirm';

  @override
  String get deleteAccountFailed => 'Couldn\'t delete the account';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get blockedEmpty =>
      'You haven\'t blocked anyone.\nYou can block an author from the “⋮” menu on their comment.';

  @override
  String get userFallback => 'User';

  @override
  String userUnblocked(String name) {
    return '$name unblocked';
  }

  @override
  String get unblock => 'Unblock';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get nameOrSurnameRequired => 'Enter a first or last name';

  @override
  String get reportReasonAbuse => 'Insults or harassment';

  @override
  String get reportReasonSpam => 'Spam or advertising';

  @override
  String get reportReasonFalse => 'False information';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get commentSentForReview =>
      'Comment sent — it will appear after the editors review it';

  @override
  String get commentSendFailed => 'Couldn\'t send the comment';

  @override
  String get loginToRate => 'Sign in to rate comments';

  @override
  String get rateSaveFailed => 'Couldn\'t save your rating';

  @override
  String get commentEdited => 'Comment updated';

  @override
  String get commentEditFailed => 'Couldn\'t update the comment';

  @override
  String get deleteCommentQuestion => 'Delete comment?';

  @override
  String get cannotUndo => 'This can\'t be undone.';

  @override
  String get commentDeleted => 'Comment deleted';

  @override
  String get commentDeleteFailed => 'Couldn\'t delete the comment';

  @override
  String get reportSent =>
      'Report sent. The editors will review it within 24 hours';

  @override
  String get reportSendFailed =>
      'The comment is hidden, but the report couldn\'t be sent. Try later or write to us via “Feedback”.';

  @override
  String blockUserQuestion(String name) {
    return 'Block $name?';
  }

  @override
  String get blockUserExplain =>
      'You won\'t see this user\'s comments anymore. The editors will be notified and will check their comments. You can unblock in “More” → “Blocked users”.';

  @override
  String get block => 'Block';

  @override
  String get userBlocked => 'User blocked';

  @override
  String get comments => 'Comments';

  @override
  String get loginToLeaveComment => 'Sign in to leave a comment.';

  @override
  String replyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String get cancelReply => 'Cancel reply';

  @override
  String get yourComment => 'Your comment…';

  @override
  String get yourReply => 'Your reply…';

  @override
  String get commentsLoadFailed => 'Couldn\'t load comments';

  @override
  String get noComments => 'No comments yet';

  @override
  String get actions => 'Actions';

  @override
  String get report => 'Report';

  @override
  String get blockUser => 'Block user';

  @override
  String get pendingReview => 'Awaiting editor review';

  @override
  String get like => 'Like';

  @override
  String get dislike => 'Dislike';

  @override
  String get reply => 'Reply';

  @override
  String get editComment => 'Edit comment';

  @override
  String get reportComment => 'Report comment';

  @override
  String get reportDetailsLabel => 'Comment (optional)';

  @override
  String get reportExplain =>
      'The comment will be hidden for you. The editors will review the report within 24 hours.';

  @override
  String get categoriesTitle => 'Sections';

  @override
  String get categoriesEmpty => 'No sections yet';

  @override
  String materialsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '$count story',
    );
    return '$_temp0';
  }

  @override
  String get categoryEmpty => 'No stories in this section yet';

  @override
  String get documentLoadFailed => 'Couldn\'t load the document.';

  @override
  String get textSize => 'Text size';

  @override
  String readingMinutes(int min) {
    return '~$min min';
  }

  @override
  String viewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count views',
      one: '$count view',
    );
    return '$_temp0';
  }

  @override
  String viewsShort(int count) {
    return '$count views';
  }

  @override
  String get readAlso => 'Read also';

  @override
  String get share => 'Share';

  @override
  String get removeFromBookmarks => 'Remove from bookmarks';

  @override
  String get addToBookmarks => 'Bookmark';

  @override
  String get badgeNew => 'New';

  @override
  String get consentRequired => 'Consent to data processing is required.';

  @override
  String get messageSent => 'Message sent';

  @override
  String get writeToUs => 'Write to us';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get phoneRequired => 'Enter your phone number';

  @override
  String get emailInvalidFeedback => 'Enter a valid email';

  @override
  String get messageLabel => 'Message';

  @override
  String get messageRequired => 'Write a message';

  @override
  String get consentText => 'I consent to data processing and accept the ';

  @override
  String get rulesLink => 'rules';

  @override
  String get editorsChoice => 'Editor\'s choice';

  @override
  String get offlineBanner =>
      'No connection — showing saved news. Pull down to refresh.';

  @override
  String get topToday => 'Top stories today';

  @override
  String get topNews => 'Top stories';

  @override
  String get latestNews => 'Latest news';

  @override
  String get noMaterials => 'No stories yet';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsIntro =>
      'Choose the sections you want push notifications for.';

  @override
  String get notificationsEnabled => 'Notifications are on';

  @override
  String get notificationsDeniedIos =>
      'Notifications are turned off. Allow them in iPhone Settings → Chrysotile News.';

  @override
  String get notificationsNoApns =>
      'Couldn\'t reach Apple\'s notification server. Check your internet and try again.';

  @override
  String get notificationsUnavailable =>
      'Notifications are unavailable right now.';

  @override
  String get enableNotifications => 'Turn on notifications';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get orWithEmail => 'or with email';

  @override
  String get socialLoginFailed =>
      'Couldn\'t sign in. Try again or use your email.';

  @override
  String get deleteAccountWarningSocial =>
      'Your profile and avatar will be deleted permanently, and Apple or Google sign-in for this app will be turned off. Your comments will remain as posted by a “Deleted user”.';

  @override
  String get navVideo => 'Video';

  @override
  String get videoTitle => 'Video';

  @override
  String get videoLoadFailed => 'Couldn\'t load videos.';

  @override
  String get videoEmpty => 'No videos yet.';
}
