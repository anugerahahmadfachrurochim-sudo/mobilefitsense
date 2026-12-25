import 'settings_content_json.dart';
import 'settings_content_item.dart';

class SettingsContentPage {
  const SettingsContentPage({
    required this.page,
    required this.locale,
    required this.items,
    this.fallback = false,
    this.version = 'settings-v1',
  });

  final String page;
  final String locale;
  final List<SettingsContentItem> items;
  final bool fallback;
  final String version;

  factory SettingsContentPage.fromJson(Map<String, dynamic> json) {
    final page = readContentString(json['page'], fallback: 'settings');
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (item) => SettingsContentItem.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .where((item) => item.title.isNotEmpty)
              .toList(growable: false)
        : const <SettingsContentItem>[];

    return SettingsContentPage(
      page: page,
      locale: readContentString(json['locale'], fallback: 'en'),
      fallback: json['fallback'] == true,
      version: readContentString(json['version'], fallback: 'settings-v1'),
      items: items,
    );
  }

  SettingsContentItem? item(String key) {
    for (final value in items) {
      if (value.key == key) return value;
    }
    return null;
  }

  List<SettingsContentItem> inSection(String section) {
    return items
        .where((item) => item.section == section)
        .toList(growable: false);
  }

  SettingsContentItem? get hero {
    for (final item in items) {
      if (item.contentType == 'hero') return item;
    }
    return items.isEmpty ? null : items.first;
  }
}
