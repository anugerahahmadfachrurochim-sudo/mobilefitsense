import 'settings_content_item.dart';
import 'settings_content_fallback_item.dart';

List<SettingsContentItem> licensesFallback(bool en) {
  const page = 'licenses';
  return [
    fallbackItem(
      key: 'licenses.hero',
      page: page,
      section: 'overview',
      type: 'hero',
      title: en ? 'Open source licenses' : 'Lisensi open source',
      body: en
          ? 'This app bundles the open source software listed below with their licenses. Tap a package to read the full terms.'
          : 'Aplikasi ini menyertakan perangkat lunak open source berikut beserta lisensinya. Ketuk salah satu untuk membaca ketentuan lengkapnya.',
      order: 10,
    ),
    fallbackItem(
      key: 'licenses.copyright',
      page: page,
      section: 'about',
      type: 'item',
      title: en ? 'Copyright' : 'Hak cipta',
      body: en
          ? '© 2026 FitSense. All rights reserved.'
          : '© 2026 FitSense. Seluruh hak cipta dilindungi.',
      order: 20,
    ),
  ];
}
