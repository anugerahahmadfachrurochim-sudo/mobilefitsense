import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import 'settings_content_item.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> profileFallback(bool en) {
  final l10n = AppLocalizations(Locale(en ? 'en' : 'id'));
  const page = 'profile';
  return [
    fallbackItem(
      key: 'profile.completion',
      page: page,
      section: 'overview',
      type: 'note',
      title: l10n.settingsFallback('settings_fallback.profile.1'),
      body: l10n.settingsFallback('settings_fallback.profile.2'),
      order: 10,
    ),
    fallbackItem(
      key: 'profile.settings',
      page: page,
      section: 'settings',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.profile.3'),
      subtitle: l10n.settingsFallback('settings_fallback.profile.4'),
      order: 20,
    ),
    fallbackItem(
      key: 'profile.notifications',
      page: page,
      section: 'settings',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.profile.5'),
      subtitle: l10n.settingsFallback('settings_fallback.profile.6'),
      order: 30,
    ),
    fallbackItem(
      key: 'profile.privacy',
      page: page,
      section: 'settings',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.profile.7'),
      subtitle: l10n.settingsFallback('settings_fallback.profile.8'),
      order: 40,
    ),
    fallbackItem(
      key: 'profile.help',
      page: page,
      section: 'settings',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.profile.9'),
      subtitle: l10n.settingsFallback('settings_fallback.profile.10'),
      order: 50,
    ),
  ];
}
