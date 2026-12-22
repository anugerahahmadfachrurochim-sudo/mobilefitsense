import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/localization/locale_controller.dart';
import 'package:mobile/utils/theme/theme_controller.dart';

class PreferencesService {
  static const themeModeKey = 'fitsense_theme_mode';
  static const localeKey = 'fitsense_locale';
  static const apiBaseUrlKey = 'fitsense_api_base_url';
  static const deviceIdKey = 'fitsense_device_id';
  static const quietHoursStartKey = 'fitsense_quiet_start';
  static const quietHoursEndKey = 'fitsense_quiet_end';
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

  /// Backend address saved on this device, or null for the build default.
  Future<String?> loadApiBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(apiBaseUrlKey)?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  /// Quiet-hours window in minutes since midnight, or null when unset.
  Future<(int, int)?> loadQuietHours() async {
    final prefs = await SharedPreferences.getInstance();
    final start = prefs.getInt(quietHoursStartKey);
    final end = prefs.getInt(quietHoursEndKey);
    if (start == null || end == null) return null;
    return (start, end);
  }

  Future<void> saveQuietHours(int startMinutes, int endMinutes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(quietHoursStartKey, startMinutes);
    await prefs.setInt(quietHoursEndKey, endMinutes);
  }

  /// Stable id for this installation, used to register its session.
  Future<String> loadOrCreateDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;
    final created =
        'device_${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}';
    await prefs.setString(deviceIdKey, created);
    return created;
  }

  Future<void> saveApiBaseUrl(String? value) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      await prefs.remove(apiBaseUrlKey);
    } else {
      await prefs.setString(apiBaseUrlKey, trimmed);
    }
  }
}
