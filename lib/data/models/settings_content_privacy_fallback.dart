import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import 'settings_content_item.dart';
import 'settings_content_point.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> privacyFallback(bool en) {
  final l10n = AppLocalizations(Locale(en ? 'en' : 'id'));
  const page = 'privacy';
  return [
    fallbackItem(
      key: 'privacy.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: l10n.settingsFallback('settings_fallback.privacy.1'),
      subtitle: l10n.settingsFallback('settings_fallback.privacy.2'),
      body: l10n.settingsFallback('settings_fallback.privacy.3'),
      order: 10,
    ),
    fallbackItem(
      key: 'privacy.location',
      page: page,
      section: 'permissions',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.privacy.4'),
      subtitle: l10n.settingsFallback('settings_fallback.privacy.5'),
      body: l10n.settingsFallback('settings_fallback.privacy.6'),
      order: 20,
    ),
    fallbackItem(
      key: 'privacy.policy',
      page: page,
      section: 'documents',
      type: 'document',
      title: l10n.settingsFallback('settings_fallback.privacy.7'),
      subtitle: l10n.settingsFallback('settings_fallback.privacy.8'),
      body: l10n.settingsFallback('settings_fallback.privacy.9'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.privacy.10'),
          body: l10n.settingsFallback('settings_fallback.privacy.11'),
        ),
      ],
      order: 30,
    ),
    fallbackItem(
      key: 'privacy.terms',
      page: page,
      section: 'documents',
      type: 'document',
      title: l10n.settingsFallback('settings_fallback.privacy.12'),
      subtitle: l10n.settingsFallback('settings_fallback.privacy.13'),
      body: l10n.settingsFallback('settings_fallback.privacy.14'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.privacy.15'),
          body: l10n.settingsFallback('settings_fallback.privacy.16'),
        ),
      ],
      order: 40,
    ),
    fallbackItem(
      key: 'privacy.export',
      page: page,
      section: 'data',
      type: 'action',
      title: l10n.settingsFallback('settings_fallback.privacy.17'),
      subtitle: l10n.settingsFallback('settings_fallback.privacy.18'),
      body: l10n.settingsFallback('settings_fallback.privacy.19'),
      order: 50,
    ),
    fallbackItem(
      key: 'privacy.delete',
      page: page,
      section: 'data',
      type: 'destructive',
      title: l10n.settingsFallback('settings_fallback.privacy.20'),
      subtitle: l10n.settingsFallback('settings_fallback.privacy.21'),
      body: l10n.settingsFallback('settings_fallback.privacy.22'),
      points: [
        SettingsContentPoint(
          title: l10n.settingsFallback('settings_fallback.privacy.23'),
          body: l10n.settingsFallback('settings_fallback.privacy.24'),
        ),
      ],
      order: 60,
    ),
    fallbackItem(
      key: 'privacy.security',
      page: page,
      section: 'security',
      type: 'note',
      title: l10n.settingsFallback('settings_fallback.privacy.25'),
      subtitle: l10n.settingsFallback('settings_fallback.privacy.26'),
      body: l10n.settingsFallback('settings_fallback.privacy.27'),
      order: 70,
    ),
  ];
}
