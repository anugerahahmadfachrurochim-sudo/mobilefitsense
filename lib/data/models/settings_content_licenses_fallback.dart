import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import 'settings_content_item.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> licensesFallback(bool en) {
  final l10n = AppLocalizations(Locale(en ? 'en' : 'id'));
  const page = 'licenses';
  return [
    fallbackItem(
      key: 'licenses.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: l10n.settingsFallback('settings_fallback.licenses.1'),
      body: l10n.settingsFallback('settings_fallback.licenses.2'),
      order: 10,
    ),
    fallbackItem(
      key: 'licenses.copyright',
      page: page,
      section: 'about',
      type: 'item',
      title: l10n.settingsFallback('settings_fallback.licenses.3'),
      body: l10n.settingsFallback('settings_fallback.licenses.4'),
      order: 20,
    ),
  ];
}
