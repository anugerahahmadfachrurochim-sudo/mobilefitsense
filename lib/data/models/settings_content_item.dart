import 'settings_content_json.dart';
import 'settings_content_point.dart';

class SettingsContentItem {
  const SettingsContentItem({
    required this.key,
    required this.page,
    required this.section,
    required this.contentType,
    required this.title,
    this.subtitle,
    this.body,
    this.points = const [],
    this.sortOrder = 0,
    this.version = 'settings-v1',
  });

  final String key;
  final String page;
  final String section;
  final String contentType;
  final String title;
  final String? subtitle;
  final String? body;
  final List<SettingsContentPoint> points;
  final int sortOrder;
  final String version;

  factory SettingsContentItem.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'];
    return SettingsContentItem(
      key: readContentString(json['key']),
      page: readContentString(json['page']),
      section: readContentString(json['section']),
      contentType: readContentString(json['contentType']),
      title: readContentString(json['title']),
      subtitle: readNullableContentString(json['subtitle']),
      body: readNullableContentString(json['body']),
      points: rawPoints is List
          ? rawPoints
                .whereType<Map>()
                .map(
                  (point) => SettingsContentPoint.fromJson(
                    Map<String, dynamic>.from(point),
                  ),
                )
                .where(
                  (point) => point.title.isNotEmpty || point.body.isNotEmpty,
                )
                .toList(growable: false)
          : const [],
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      version: readContentString(json['version'], fallback: 'settings-v1'),
    );
  }
}
