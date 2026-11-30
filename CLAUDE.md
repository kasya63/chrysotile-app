# Chrysotile News (Хризотил КМ)

Flutter news-reader app for the WordPress site https://chrysotile.kz (local news of Zhitikara / Kostanay region). Client: editorial office «Хризотил КМ» (contact in policies: editor@km.kz). UI and all user-facing text are in Russian.

## Identifiers

| | |
|---|---|
| iOS bundle id | `kz.chrysotile.chrysotileApp` (team `CM4798C3F7`, iPhone only: `TARGETED_DEVICE_FAMILY = 1`) |
| App Store Connect app id | 6829264758 |
| Android applicationId | `kz.chrysotile.chrysotile_app` |
| Version | `pubspec.yaml` → `version: X.Y.Z+build`; every store upload needs a higher build number |

## Layout

- `lib/core/` — `api/chrysotile_api.dart` (Dio client), `config/app_config.dart` (base URLs, policy URLs), `models/`, `notifications/push_service.dart` (FCM + local notifications), `storage/` (bookmarks, tokens, moderation, search history, text scale), `theme/`.
- `lib/features/` — `feed` (home, article, comments, moderation), `categories`, `search`, `bookmarks` (folders), `auth`, `profile` (notifications topics, feedback, blocked users, account deletion), `legal`, `shell` (bottom nav).
- State: Riverpod. Images: cached_network_image. HTML articles: flutter_widget_from_html_core (no WebView).
- `wordpress/mu-plugins/` — server side: `chrysotile-mobile-api.php` (REST `chrysotile/v1`, JWT auth, comments, reports) and `chrysotile-mobile-push.php` (FCM pushes on publish, per-category topics). Deployed to the server by hand (`ssh chrysotile`).
- `assets/legal/*.md` — privacy policy, terms, account deletion (mirrored on chrysotile.kz `/privacy-policy/`, `/terms/`, `/delete-account/`).
- `scripts/` — `release_ios.sh` (bump build, archive, upload to App Store Connect, commit/tag), `start-simulators.sh` (iPhone 17 Pro sim + Pixel_7 emulator), server bootstrap scripts.
- `store/` — store listing materials (texts, graphics, screenshots) for Google Play and App Store.

## Commands

```bash
export PATH="$HOME/try_flutter/flutter/bin:$PATH"
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release   # → build/app/outputs/bundle/release/app-release.aab
scripts/release_ios.sh              # iOS build + upload
```

Java for keytool/jarsigner: `/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin`.

## Signing and secrets (never commit)

- Android: `android/upload-keystore.p12` + `android/key.properties` (alias `upload`). Without `key.properties` the release build silently falls back to debug signing — check before uploading.
- `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist` are tied to the current package / bundle ids.
- FCM service-account JSON lives only on the server.

## Store rules learned the hard way

- Apple: comment UGC needs report + block + account deletion (Guideline 1.2); review notes must explain features; 4.2.2 "minimum functionality" was raised once — keep adding native features that the website lacks (widgets, offline reading).
- Google Play: new personal developer accounts need closed testing with 12+ testers for 14 days before production; only AAB uploads; Data safety answers are in `store/google-play/README.md`.

## Conventions

- Commit messages in English, imperative, with the version suffix when bumped (e.g. `…; 1.0.4+9`).
- Build outputs, APK/AAB/IPA and `Claude outputs/` are not tracked.
