import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fonts bundled in `assets/fonts/`. All of them cover Kazakh letters
/// (ә ғ қ ң ө ұ ү һ і) — Manrope was dropped for that reason.
class AppFonts {
  static const onest = 'Onest';
  static const golos = 'Golos Text';
  static const montserrat = 'Montserrat';
  static const inter = 'Inter';
  static const serif = 'PT Serif';

  static const defaultFont = onest;
  static const uiFonts = [onest, golos, montserrat, inter];
}

@immutable
class Appearance {
  const Appearance({
    this.themeMode = ThemeMode.system,
    this.font = AppFonts.defaultFont,
    this.serifBody = false,
  });

  final ThemeMode themeMode;

  /// Font of the whole interface.
  final String font;

  /// Article body in PT Serif instead of [font].
  final bool serifBody;

  String get bodyFont => serifBody ? AppFonts.serif : font;

  Appearance copyWith({ThemeMode? themeMode, String? font, bool? serifBody}) {
    return Appearance(
      themeMode: themeMode ?? this.themeMode,
      font: font ?? this.font,
      serifBody: serifBody ?? this.serifBody,
    );
  }
}

final appearanceProvider =
    StateNotifierProvider<AppearanceNotifier, Appearance>((ref) {
  return AppearanceNotifier();
});

/// Kept for existing widgets that only need the theme mode.
final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(appearanceProvider).themeMode;
});

class AppearanceNotifier extends StateNotifier<Appearance> {
  AppearanceNotifier() : super(const Appearance()) {
    _load();
  }

  static const _themeKey = 'chrysotile_theme_mode_v1';
  static const _fontKey = 'chrysotile_font_v1';
  static const _serifKey = 'chrysotile_serif_body_v1';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeName = prefs.getString(_themeKey);
    final font = prefs.getString(_fontKey);
    state = Appearance(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == themeName,
        orElse: () => ThemeMode.system,
      ),
      font: AppFonts.uiFonts.contains(font) ? font! : AppFonts.defaultFont,
      serifBody: prefs.getBool(_serifKey) ?? false,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  Future<void> setFont(String font) async {
    if (!AppFonts.uiFonts.contains(font)) {
      return;
    }
    state = state.copyWith(font: font);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fontKey, font);
  }

  Future<void> setSerifBody(bool value) async {
    state = state.copyWith(serifBody: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_serifKey, value);
  }
}
