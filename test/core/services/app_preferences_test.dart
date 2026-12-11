import 'package:capiz_connect/core/services/app_preferences.dart';
import 'package:capiz_connect/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Theme and language preferences persist', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await AppPreferences.load();

    expect(preferences.themeMode, ThemeMode.system);
    expect(preferences.colorPalette, AppColorPalette.ocean);
    expect(preferences.locale, const Locale('en'));

    await preferences.setThemeMode(ThemeMode.dark);
    await preferences.setColorPalette(AppColorPalette.civic);
    await preferences.setLocale(const Locale('fil'));

    final restored = await AppPreferences.load();
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.colorPalette, AppColorPalette.civic);
    expect(restored.locale, const Locale('fil'));
  });

  test('Invalid stored preferences use safe defaults', () async {
    SharedPreferences.setMockInitialValues({
      'settings.theme': 'unknown',
      'settings.colorPalette': 'unknown',
      'settings.locale': 'unknown',
    });

    final preferences = await AppPreferences.load();
    expect(preferences.themeMode, ThemeMode.system);
    expect(preferences.colorPalette, AppColorPalette.ocean);
    expect(preferences.locale, const Locale('en'));
  });
}
