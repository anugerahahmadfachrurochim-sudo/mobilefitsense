import 'settings_content_item.dart';
import 'settings_content_point.dart';

SettingsContentItem fallbackItem({
  required String key,
  required String page,
  required String section,
  required String type,
  required String title,
  String? subtitle,
  String? body,
  List<SettingsContentPoint> points = const [],
  int order = 0,
}) {
  return SettingsContentItem(
    key: key,
    page: page,
    section: section,
    contentType: type,
    title: title,
    subtitle: subtitle,
    body: body,
    points: points,
    sortOrder: order,
  );
}
