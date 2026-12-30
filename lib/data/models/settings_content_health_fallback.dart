import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> healthFallback(bool en) {
  final l10n = AppLocalizations(Locale(en ? 'en' : 'id'));
  const page = 'health';
  return [
    fallbackItem(
      key: 'health.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: l10n.settingsFallback('settings_fallback.health.1'),
      subtitle: l10n.settingsFallback('settings_fallback.health.2'),
      body: l10n.settingsFallback('settings_fallback.health.3'),
      order: 10,
    ),
    fallbackItem(
      key: 'health.center',
      page: page,
      section: 'overview',
      type: 'section',
      title: l10n.settingsFallback('settings_fallback.health.4'),
      subtitle: l10n.settingsFallback('settings_fallback.health.5'),
      body: l10n.settingsFallback('settings_fallback.health.6'),
      order: 15,
    ),
    fallbackItem(
      key: 'health.body_metrics',
      page: page,
      section: 'records',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.health.7'),
      subtitle: l10n.settingsFallback('settings_fallback.health.8'),
      body: l10n.settingsFallback('settings_fallback.health.9'),
      order: 20,
    ),
    fallbackItem(
      key: 'health.measurements',
      page: page,
      section: 'records',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.health.10'),
      subtitle: l10n.settingsFallback('settings_fallback.health.11'),
      body: l10n.settingsFallback('settings_fallback.health.12'),
      order: 30,
    ),
    fallbackItem(
      key: 'health.goals',
      page: page,
      section: 'planning',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.health.13'),
      subtitle: l10n.settingsFallback('settings_fallback.health.14'),
      body: l10n.settingsFallback('settings_fallback.health.15'),
      order: 40,
    ),
    fallbackItem(
      key: 'health.assessment',
      page: page,
      section: 'screening',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.health.16'),
      subtitle: l10n.settingsFallback('settings_fallback.health.17'),
      body: l10n.settingsFallback('settings_fallback.health.18'),
      order: 50,
    ),
    fallbackItem(
      key: 'health.symptoms',
      page: page,
      section: 'screening',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.health.19'),
      subtitle: l10n.settingsFallback('settings_fallback.health.20'),
      body: l10n.settingsFallback('settings_fallback.health.21'),
      order: 60,
    ),
    fallbackItem(
      key: 'health.nutrition',
      page: page,
      section: 'planning',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.health.22'),
      subtitle: l10n.settingsFallback('settings_fallback.health.23'),
      body: l10n.settingsFallback('settings_fallback.health.24'),
      order: 70,
    ),
    fallbackItem(
      key: 'health.quality',
      page: page,
      section: 'quality',
      type: 'note',
      title: l10n.settingsFallback('settings_fallback.health.25'),
      subtitle: l10n.settingsFallback('settings_fallback.health.26'),
      body: l10n.settingsFallback('settings_fallback.health.27'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.health.28'),
          body: l10n.settingsFallback('settings_fallback.health.29'),
        ),
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.health.30'),
          body: l10n.settingsFallback('settings_fallback.health.31'),
        ),
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.health.32'),
          body: l10n.settingsFallback('settings_fallback.health.33'),
        ),
      ],
      order: 80,
    ),
  ];
}
