import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import 'settings_content_item.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> settingsFallback(bool en) {
  final l10n = AppLocalizations(Locale(en ? 'en' : 'id'));
  const page = 'settings';
  return [
    fallbackItem(
      key: 'settings.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: l10n.settingsFallback('settings_fallback.settings.1'),
      subtitle: l10n.settingsFallback('settings_fallback.settings.2'),
      body: l10n.settingsFallback('settings_fallback.settings.3'),
      order: 10,
    ),
    fallbackItem(
      key: 'settings.account',
      page: page,
      section: 'sections',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.settings.4'),
      subtitle: l10n.settingsFallback('settings_fallback.settings.5'),
      order: 20,
    ),
    fallbackItem(
      key: 'settings.notifications',
      page: page,
      section: 'sections',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.settings.6'),
      subtitle: l10n.settingsFallback('settings_fallback.settings.7'),
      order: 30,
    ),
    fallbackItem(
      key: 'settings.health',
      page: page,
      section: 'sections',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.settings.8'),
      subtitle: l10n.settingsFallback('settings_fallback.settings.9'),
      order: 40,
    ),
    fallbackItem(
      key: 'settings.privacy',
      page: page,
      section: 'sections',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.settings.10'),
      subtitle: l10n.settingsFallback('settings_fallback.settings.11'),
      order: 50,
    ),
    fallbackItem(
      key: 'settings.help',
      page: page,
      section: 'sections',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.settings.12'),
      subtitle: l10n.settingsFallback('settings_fallback.settings.13'),
      order: 60,
    ),
  ];
}
