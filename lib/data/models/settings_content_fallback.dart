import 'settings_content_account_fallback.dart';
import 'settings_content_health_fallback.dart';
import 'settings_content_help_fallback.dart';
import 'settings_content_licenses_fallback.dart';
import 'settings_content_notifications_fallback.dart';
import 'settings_content_privacy_fallback.dart';
import 'settings_content_profile_fallback.dart';
import 'settings_content_settings_fallback.dart';
import 'settings_content_item.dart';
import 'settings_content_page.dart';

class SettingsContentFallback {
  const SettingsContentFallback._();

  static SettingsContentPage forPage(String page, {bool english = false}) {
    final locale = english ? 'en' : 'id';
    final items = switch (page) {
      'profile' => profileFallback(english),
      'settings' => settingsFallback(english),
      'account' => accountFallback(english),
      'notifications' => notificationsFallback(english),
      'health' => healthFallback(english),
      'privacy' => privacyFallback(english),
      'help' => helpFallback(english),
      'licenses' => licensesFallback(english),
      _ => <SettingsContentItem>[],
    };
    return SettingsContentPage(
      page: page,
      locale: locale,
      fallback: true,
      items: items,
    );
  }
}
