import 'app_text_item.dart';
import 'app_text_json.dart';

/// The bilingual UI catalog returned by `GET /api/content/text`.
class AppTextBundle {
  const AppTextBundle({
    this.version = 'app-text-v1',
    this.page,
    this.items = const [],
  });

  final String version;
  final String? page;
  final List<AppTextItem> items;

  bool get isEmpty => items.isEmpty;

  factory AppTextBundle.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (item) => AppTextItem.fromJson(Map<String, dynamic>.from(item)),
              )
              .where((item) => item.key.isNotEmpty)
              .toList(growable: false)
        : const <AppTextItem>[];

    return AppTextBundle(
      version: readTextString(json['version'], fallback: 'app-text-v1'),
      page: readNullableTextString(json['page']),
      items: items,
    );
  }

  Map<String, dynamic> toJson() => {
    'version': version,
    'page': page,
    'items': [for (final item in items) item.toJson()],
  };
}
