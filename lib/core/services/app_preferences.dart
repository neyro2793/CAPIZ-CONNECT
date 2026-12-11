import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class AppPreferences {
  AppPreferences._(this._preferences);

  static const _themeKey = 'settings.theme';
  static const _colorPaletteKey = 'settings.colorPalette';
  static const _localeKey = 'settings.locale';

  final SharedPreferences _preferences;

  static Future<AppPreferences> load() async {
    return AppPreferences._(await SharedPreferences.getInstance());
  }

  ThemeMode get themeMode {
    return ThemeMode.values.asNameMap()[_preferences.getString(_themeKey)] ??
        ThemeMode.system;
  }

  AppColorPalette get colorPalette {
    return AppColorPalette.values.asNameMap()[_preferences.getString(
          _colorPaletteKey,
        )] ??
        AppColorPalette.ocean;
  }

  Locale get locale {
    return switch (_preferences.getString(_localeKey)) {
      'fil' => const Locale('fil'),
      _ => const Locale('en'),
    };
  }

  Future<void> setThemeMode(ThemeMode value) async {
    await _preferences.setString(_themeKey, value.name);
  }

  Future<void> setColorPalette(AppColorPalette value) async {
    await _preferences.setString(_colorPaletteKey, value.name);
  }

  Future<void> setLocale(Locale value) async {
    final languageCode = value.languageCode == 'fil' ? 'fil' : 'en';
    await _preferences.setString(_localeKey, languageCode);
  }
}
