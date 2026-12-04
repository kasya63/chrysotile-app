class AppConfig {
  /// Overridable only for testing (e.g. an unreachable host to check
  /// offline mode): `--dart-define=API_BASE_URL=...`.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://chrysotile.kz/wp-json/chrysotile/v1',
  );
  static const siteName = 'Хризотил КМ';

  /// Test build with the «Видео» tab: `--dart-define=VIDEO_TEST=true`.
  static const videoTest = bool.fromEnvironment('VIDEO_TEST');

  /// Variant B of the video test: JSON list of our own MP4 files.
  static const videoFilesListUrl = String.fromEnvironment(
    'VIDEO_FILES_URL',
    defaultValue: 'https://chrysotile.kz/video-test/list.json',
  );

  /// Newspaper's YouTube channel (Shorts for variant A).
  static const youtubeChannelId = 'UCAkrsp_48W7tEdthJgzu9aA';
  static const siteUrl = 'https://chrysotile.kz';
  static const privacyPolicyUrl = 'https://chrysotile.kz/privacy-policy/';
  static const termsUrl = 'https://chrysotile.kz/terms/';
  static const accountDeletionUrl = 'https://chrysotile.kz/delete-account/';
  static const supportEmail = 'editor@km.kz';
  static const editorialPhone = '+77143522599';
  static const editorialPhoneDisplay = '+7 7143 52-25-99';
  static const materialsRulesUrl = 'https://chrysotile.kz/rulse_use_material/';

  static const privacyPolicyAsset = 'assets/legal/privacy_policy_ru.md';
  static const termsAsset = 'assets/legal/terms_ru.md';
}
