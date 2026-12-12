import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/localization/locale_controller.dart';
import 'package:mobile/utils/theme/theme_controller.dart';

class PreferencesService {
  static const themeModeKey = 'fitsense_theme_mode';
  static const localeKey = 'fitsense_locale';
  static const notificationWorkoutKey = 'fitsense_notify_workout';
  static const notificationHealthKey = 'fitsense_notify_health';
  static const notificationInsightsKey = 'fitsense_notify_insights';
  static const notificationMarketingKey = 'fitsense_notify_marketing';
  static const notificationCenterKey = 'fitsense_notify_center';

  Future<bool> loadFlag(String key, {bool fallback = true}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? fallback;
  }

  Future<void> saveFlag(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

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
