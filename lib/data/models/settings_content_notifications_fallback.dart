import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> notificationsFallback(bool en) {
  final l10n = AppLocalizations(Locale(en ? 'en' : 'id'));
  const page = 'notifications';
  return [
    fallbackItem(
      key: 'notifications.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: l10n.settingsFallback('settings_fallback.notifications.1'),
      subtitle: l10n.settingsFallback('settings_fallback.notifications.2'),
      body: l10n.settingsFallback('settings_fallback.notifications.3'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.notifications.4'),
          body: l10n.settingsFallback('settings_fallback.notifications.5'),
        ),
      ],
      order: 10,
    ),
    fallbackItem(
      key: 'notifications.master',
      page: page,
      section: 'categories',
      type: 'switch',
      title: l10n.settingsFallback('settings_fallback.notifications.6'),
      subtitle: l10n.settingsFallback('settings_fallback.notifications.7'),
      body: l10n.settingsFallback('settings_fallback.notifications.8'),
      order: 20,
    ),
    fallbackItem(
      key: 'notifications.workout',
      page: page,
      section: 'categories',
      type: 'switch',
      title: l10n.settingsFallback('settings_fallback.notifications.9'),
      subtitle: l10n.settingsFallback('settings_fallback.notifications.10'),
      body: l10n.settingsFallback('settings_fallback.notifications.11'),
      order: 30,
    ),
    fallbackItem(
      key: 'notifications.health',
      page: page,
      section: 'categories',
      type: 'switch',
      title: l10n.settingsFallback('settings_fallback.notifications.12'),
      subtitle: l10n.settingsFallback('settings_fallback.notifications.13'),
      body: l10n.settingsFallback('settings_fallback.notifications.14'),
      order: 40,
    ),
    fallbackItem(
      key: 'notifications.insights',
      page: page,
      section: 'categories',
      type: 'switch',
      title: l10n.settingsFallback('settings_fallback.notifications.15'),
      subtitle: l10n.settingsFallback('settings_fallback.notifications.16'),
      body: l10n.settingsFallback('settings_fallback.notifications.17'),
      order: 50,
    ),
    fallbackItem(
      key: 'notifications.marketing',
      page: page,
      section: 'categories',
      type: 'switch',
      title: l10n.settingsFallback('settings_fallback.notifications.18'),
      subtitle: l10n.settingsFallback('settings_fallback.notifications.19'),
      body: l10n.settingsFallback('settings_fallback.notifications.20'),
      order: 60,
    ),
    fallbackItem(
      key: 'notifications.delivery',
      page: page,
      section: 'delivery',
      type: 'section',
      title: l10n.settingsFallback('settings_fallback.notifications.21'),
      subtitle: l10n.settingsFallback('settings_fallback.notifications.22'),
      body: l10n.settingsFallback('settings_fallback.notifications.23'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.notifications.24'),
          body: l10n.settingsFallback('settings_fallback.notifications.25'),
        ),
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.notifications.26'),
          body: l10n.settingsFallback('settings_fallback.notifications.27'),
        ),
      ],
      order: 70,
    ),
    fallbackItem(
      key: 'notifications.quiet_hours',
      page: page,
      section: 'delivery',
      type: 'item',
      title: l10n.settingsFallback('settings_fallback.notifications.28'),
      subtitle: l10n.settingsFallback('settings_fallback.notifications.29'),
      body: l10n.settingsFallback('settings_fallback.notifications.30'),
      order: 80,
    ),
    fallbackItem(
      key: 'notifications.storage',
      page: page,
      section: 'delivery',
      type: 'note',
      title: l10n.settingsFallback('settings_fallback.notifications.31'),
      subtitle: l10n.settingsFallback('settings_fallback.notifications.32'),
      body: l10n.settingsFallback('settings_fallback.notifications.33'),
      order: 90,
    ),
  ];
}
