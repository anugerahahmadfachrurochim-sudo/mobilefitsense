import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> helpFallback(bool en) {
  final l10n = AppLocalizations(Locale(en ? 'en' : 'id'));
  const page = 'help';
  return [
    fallbackItem(
      key: 'help.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: l10n.settingsFallback('settings_fallback.help.1'),
      subtitle: l10n.settingsFallback('settings_fallback.help.2'),
      body: l10n.settingsFallback('settings_fallback.help.3'),
      order: 10,
    ),
    fallbackItem(
      key: 'help.center',
      page: page,
      section: 'overview',
      type: 'section',
      title: l10n.settingsFallback('settings_fallback.help.4'),
      subtitle: l10n.settingsFallback('settings_fallback.help.5'),
      body: l10n.settingsFallback('settings_fallback.help.6'),
      order: 15,
    ),
    fallbackItem(
      key: 'help.faq.heading',
      page: page,
      section: 'faq',
      type: 'section',
      title: l10n.settingsFallback('settings_fallback.help.7'),
      subtitle: l10n.settingsFallback('settings_fallback.help.8'),
      order: 18,
    ),
    fallbackItem(
      key: 'help.faq.profile',
      page: page,
      section: 'faq',
      type: 'faq',
      title: l10n.settingsFallback('settings_fallback.help.9'),
      subtitle: l10n.settingsFallback('settings_fallback.help.10'),
      body: l10n.settingsFallback('settings_fallback.help.11'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.help.12'),
          body: l10n.settingsFallback('settings_fallback.help.13'),
        ),
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.help.14'),
          body: l10n.settingsFallback('settings_fallback.help.15'),
        ),
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.help.16'),
          body: l10n.settingsFallback('settings_fallback.help.17'),
        ),
      ],
      order: 20,
    ),
    fallbackItem(
      key: 'help.faq.notifications',
      page: page,
      section: 'faq',
      type: 'faq',
      title: l10n.settingsFallback('settings_fallback.help.18'),
      subtitle: l10n.settingsFallback('settings_fallback.help.19'),
      body: l10n.settingsFallback('settings_fallback.help.20'),
      order: 30,
    ),
    fallbackItem(
      key: 'help.faq.health',
      page: page,
      section: 'faq',
      type: 'faq',
      title: l10n.settingsFallback('settings_fallback.help.21'),
      subtitle: l10n.settingsFallback('settings_fallback.help.22'),
      body: l10n.settingsFallback('settings_fallback.help.23'),
      order: 40,
    ),
    fallbackItem(
      key: 'help.faq.privacy',
      page: page,
      section: 'faq',
      type: 'faq',
      title: l10n.settingsFallback('settings_fallback.help.24'),
      subtitle: l10n.settingsFallback('settings_fallback.help.25'),
      body: l10n.settingsFallback('settings_fallback.help.26'),
      order: 50,
    ),
    fallbackItem(
      key: 'help.support',
      page: page,
      section: 'support',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.help.27'),
      subtitle: l10n.settingsFallback('settings_fallback.help.28'),
      body: l10n.settingsFallback('settings_fallback.help.29'),
      order: 60,
    ),
    fallbackItem(
      key: 'help.licenses',
      page: page,
      section: 'about',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.help.30'),
      subtitle: l10n.settingsFallback('settings_fallback.help.31'),
      body: l10n.settingsFallback('settings_fallback.help.32'),
      order: 70,
    ),
    fallbackItem(
      key: 'help.version',
      page: page,
      section: 'about',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.help.33'),
      subtitle: l10n.settingsFallback('settings_fallback.help.34'),
      body: l10n.settingsFallback('settings_fallback.help.35'),
      order: 80,
    ),
  ];
}
