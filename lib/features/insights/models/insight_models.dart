import '../../../common/models/insight_priority.dart';

class InsightItem {
  const InsightItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.evidence,
    required this.recommendedActions,
    this.priority = InsightPriority.normal,
    this.disclaimer = '',
    this.generatedAt,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> evidence;
  final List<String> recommendedActions;
  final InsightPriority priority;
  final String disclaimer;
  final DateTime? generatedAt;

  factory InsightItem.fromJson(Map<String, dynamic> json) {
    return InsightItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      evidence: _strings(json['evidence']),
      recommendedActions: _strings(json['recommendedActions']),
      priority: _priority(json['priority'] as String?),
      disclaimer: json['disclaimer'] as String? ?? '',
      generatedAt: DateTime.tryParse(json['generatedAt'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'summary': summary,
    'evidence': evidence,
    'recommendedActions': recommendedActions,
    'priority': priority.name,
    'disclaimer': disclaimer,
    if (generatedAt != null)
      'generatedAt': generatedAt!.toUtc().toIso8601String(),
  };
}

class InsightFeedModel {
  const InsightFeedModel({this.items = const []});

  final List<InsightItem> items;

  factory InsightFeedModel.fromJson(Object? json) {
    final source = json is Map<String, dynamic> ? json['items'] : json;
    if (source is! List) return const InsightFeedModel();
    final seen = <String>{};
    return InsightFeedModel(
      items: [
        for (final item in source.whereType<Map<String, dynamic>>().map(
          InsightItem.fromJson,
        ))
          if (seen.add(item.title)) item,
      ],
    );
  }
}

InsightPriority _priority(String? value) => switch (value) {
  'low' => InsightPriority.low,
  'high' => InsightPriority.high,
  _ => InsightPriority.normal,
};

List<String> _strings(Object? value) {
  if (value is! List) return const [];
  return value.whereType<String>().toList(growable: false);
}
