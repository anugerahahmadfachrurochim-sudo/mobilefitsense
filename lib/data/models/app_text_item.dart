import 'app_text_json.dart';

/// One bilingual text entry keyed by its stable catalog key.
class AppTextItem {
  const AppTextItem({
    required this.key,
    required this.page,
    this.id,
    this.en,
    this.sortOrder = 0,
  });

  final String key;
  final String page;
  final String? id;
  final String? en;
  final int sortOrder;

  String? valueFor(String languageCode) => languageCode == 'id' ? id : en;

  factory AppTextItem.fromJson(Map<String, dynamic> json) {
    return AppTextItem(
      key: readTextString(json['key']),
      page: readTextString(json['page']),
      id: readNullableTextString(json['id']),
      en: readNullableTextString(json['en']),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'key': key,
    'page': page,
    'id': id,
    'en': en,
    'sortOrder': sortOrder,
  };
}
