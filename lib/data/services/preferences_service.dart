import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/localization/locale_controller.dart';
import 'package:mobile/utils/theme/theme_controller.dart';

class PreferencesService {
  static const themeModeKey = 'fitsense_theme_mode';
  static const localeKey = 'fitsense_locale';

  Future<FitSenseThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return themeModeFromName(prefs.getString(themeModeKey));
  }

  Future<void> saveThemeMode(FitSenseThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(themeModeKey, mode.name);
  }

  Future<Locale> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return localeFromLanguageCode(prefs.getString(localeKey));
  }

  Future<void> saveLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(localeKey, locale.languageCode);
  }
}
