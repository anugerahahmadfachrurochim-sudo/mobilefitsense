class HomeModel {
  const HomeModel({
    required this.date,
    required this.activeMinutes,
    required this.caloriesBurned,
    required this.completedWorkouts,
    required this.activeDays,
    required this.averageHeartRate,
    required this.consistencyPercent,
    required this.insights,
  });

  final DateTime date;
  final int activeMinutes;
  final double caloriesBurned;
  final int completedWorkouts;
  final int activeDays;
  final int averageHeartRate;
  final int consistencyPercent;
  final List<InsightModel> insights;

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    return HomeModel(
      date: _requiredDate(json['date']),
      activeMinutes: (json['activeMinutes'] as num?)?.toInt() ?? 0,
      caloriesBurned: (json['caloriesBurned'] as num?)?.toDouble() ?? 0,
      completedWorkouts: (json['completedWorkouts'] as num?)?.toInt() ?? 0,
      activeDays: (json['activeDays'] as num?)?.toInt() ?? 0,
      averageHeartRate: (json['averageHeartRate'] as num?)?.toInt() ?? 0,
      consistencyPercent: (json['consistencyPercent'] as num?)?.toInt() ?? 0,
      insights: ((json['insights'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(InsightModel.fromJson)
          .toList(growable: false),
    );
  }
}

DateTime _requiredDate(Object? value) {
  if (value is String) {
    return DateTime.tryParse(value) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }
  return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}

class InsightModel {
  const InsightModel({
    required this.id,
    required this.category,
    required this.priority,
    required this.title,
    required this.summary,
    required this.evidence,
    required this.recommendedActions,
    required this.disclaimer,
    required this.modelVersion,
  });

  final String id;
  final String category;
  final String priority;
  final String title;
  final String summary;
  final List<String> evidence;
  final List<String> recommendedActions;
  final String disclaimer;
  final String modelVersion;

  factory InsightModel.fromJson(Map<String, dynamic> json) {
    return InsightModel(
      id: json['id'] as String? ?? '',
      category: json['category'] as String? ?? 'consistency',
      priority: json['priority'] as String? ?? 'normal',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      evidence: _stringList(json['evidence']),
      recommendedActions: _stringList(json['recommendedActions']),
      disclaimer: json['disclaimer'] as String? ?? '',
      modelVersion: json['modelVersion'] as String? ?? '',
    );
  }
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<String>().toList(growable: false);
}
