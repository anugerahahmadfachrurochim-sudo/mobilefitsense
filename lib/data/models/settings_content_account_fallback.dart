import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> accountFallback(bool en) {
  final l10n = AppLocalizations(Locale(en ? 'en' : 'id'));
  const page = 'account';
  return [
    fallbackItem(
      key: 'account.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: l10n.settingsFallback('settings_fallback.account.1'),
      subtitle: l10n.settingsFallback('settings_fallback.account.2'),
      body: l10n.settingsFallback('settings_fallback.account.3'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.account.4'),
          body: l10n.settingsFallback('settings_fallback.account.5'),
        ),
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.account.6'),
          body: l10n.settingsFallback('settings_fallback.account.7'),
        ),
      ],
      order: 10,
    ),
    fallbackItem(
      key: 'account.profile',
      page: page,
      section: 'profile',
      type: 'item',
      title: l10n.settingsFallback('settings_fallback.account.8'),
      subtitle: l10n.settingsFallback('settings_fallback.account.9'),
      body: l10n.settingsFallback('settings_fallback.account.10'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.account.11'),
          body: l10n.settingsFallback('settings_fallback.account.12'),
        ),
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.account.13'),
          body: l10n.settingsFallback('settings_fallback.account.14'),
        ),
      ],
      order: 20,
    ),
    fallbackItem(
      key: 'account.email',
      page: page,
      section: 'profile',
      type: 'item',
      title: l10n.settingsFallback('settings_fallback.account.15'),
      subtitle: l10n.settingsFallback('settings_fallback.account.16'),
      body: l10n.settingsFallback('settings_fallback.account.17'),
      order: 30,
    ),
    fallbackItem(
      key: 'account.language',
      page: page,
      section: 'preferences',
      type: 'item',
      title: l10n.settingsFallback('settings_fallback.account.18'),
      subtitle: l10n.settingsFallback('settings_fallback.account.19'),
      body: l10n.settingsFallback('settings_fallback.account.20'),
      order: 40,
    ),
    fallbackItem(
      key: 'account.appearance',
      page: page,
      section: 'preferences',
      type: 'item',
      title: l10n.settingsFallback('settings_fallback.account.21'),
      subtitle: l10n.settingsFallback('settings_fallback.account.22'),
      body: l10n.settingsFallback('settings_fallback.account.23'),
      order: 50,
    ),
    fallbackItem(
      key: 'account.security',
      page: page,
      section: 'security',
      type: 'note',
      title: l10n.settingsFallback('settings_fallback.account.24'),
      subtitle: l10n.settingsFallback('settings_fallback.account.25'),
      body: l10n.settingsFallback('settings_fallback.account.26'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.account.27'),
          body: l10n.settingsFallback('settings_fallback.account.28'),
        ),
      ],
      order: 60,
    ),
  ];
}
