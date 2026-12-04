import 'package:chrysotile_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:chrysotile_app/l10n/app_localizations.dart';

/// Interface languages. Articles stay in the language the editors publish
/// them in; only the app's own texts are translated.
const supportedAppLocales = [Locale('ru'), Locale('kk'), Locale('en')];

/// Language names as shown in the picker, each in its own language.
const appLanguageNames = {'kk': 'Қазақша', 'ru': 'Русский', 'en': 'English'};

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Strings for code without a [BuildContext] (API errors, notification
/// channels). Kept in sync with the app's current locale by [ChrysotileApp].
class L10n {
  static AppLocalizations current = lookupAppLocalizations(const Locale('ru'));

  static void update(Locale locale) {
    current = lookupAppLocalizations(resolve(locale));
  }

  /// The nearest supported locale; Russian when nothing matches.
  static Locale resolve(Locale? locale) {
    final code = locale?.languageCode;
    for (final supported in supportedAppLocales) {
      if (supported.languageCode == code) {
        return supported;
      }
    }
    return const Locale('ru');
  }
}

extension FolderNames on AppLocalizations {
  /// The built-in "Read later" folder is stored with a Russian name; show it
  /// in the interface language. User folders keep the name they were given.
  String folderName(String id, String name) =>
      id == 'read_later' ? readLaterFolder : name;
}

/// Chosen interface language: null follows the phone's language.
final appLocaleProvider =
    StateNotifierProvider<AppLocaleNotifier, Locale?>((ref) {
  return AppLocaleNotifier();
});

class AppLocaleNotifier extends StateNotifier<Locale?> {
  AppLocaleNotifier() : super(null) {
    _load();
  }

  static const _key = 'chrysotile_locale_v1';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (appLanguageNames.containsKey(code)) {
      state = Locale(code!);
    }
  }

  /// [code] is 'ru', 'kk', 'en' or null for the phone's language.
  Future<void> setLanguage(String? code) async {
    final prefs = await SharedPreferences.getInstance();
    if (code == null || !appLanguageNames.containsKey(code)) {
      state = null;
      await prefs.remove(_key);
      return;
    }
    state = Locale(code);
    await prefs.setString(_key, code);
  }
}
