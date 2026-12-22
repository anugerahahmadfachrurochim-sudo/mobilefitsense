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
    this.streakDays = 0,
    this.caloriesConsumed = 0,
    this.calorieTarget = 2000,
    this.activeMinuteTarget = 30,
    this.weeklyWorkoutTarget = 3,
    this.weightKg,
    this.heightCm,
    this.lastWorkoutTitle,
    this.lastWorkoutAt,
  });

  final DateTime date;
  final int activeMinutes;
  final double caloriesBurned;
  final int completedWorkouts;
  final int activeDays;
  final int averageHeartRate;
  final int consistencyPercent;
  final List<InsightModel> insights;
  final int streakDays;
  final double caloriesConsumed;
  final int calorieTarget;
  final int activeMinuteTarget;
  final int weeklyWorkoutTarget;
  final double? weightKg;
  final double? heightCm;
  final String? lastWorkoutTitle;
  final DateTime? lastWorkoutAt;

  /// BMI from the latest weight and profile height, or null.
  double? get bmi {
    final weight = weightKg;
    final height = heightCm;
    if (weight == null || height == null || height <= 0) return null;
    final meters = height / 100;
    return weight / (meters * meters);
  }

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    return HomeModel(
      date: _requiredDate(json['date']),
      activeMinutes: (json['activeMinutes'] as num?)?.toInt() ?? 0,
      caloriesBurned: (json['caloriesBurned'] as num?)?.toDouble() ?? 0,
      completedWorkouts: (json['completedWorkouts'] as num?)?.toInt() ?? 0,
      activeDays: (json['activeDays'] as num?)?.toInt() ?? 0,
      averageHeartRate: (json['averageHeartRate'] as num?)?.toInt() ?? 0,
      consistencyPercent: (json['consistencyPercent'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      caloriesConsumed: (json['caloriesConsumed'] as num?)?.toDouble() ?? 0,
      calorieTarget: (json['calorieTarget'] as num?)?.toInt() ?? 2000,
      activeMinuteTarget: (json['activeMinuteTarget'] as num?)?.toInt() ?? 30,
      weeklyWorkoutTarget: (json['weeklyWorkoutTarget'] as num?)?.toInt() ?? 3,
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      lastWorkoutTitle: json['lastWorkoutTitle'] as String?,
      lastWorkoutAt: DateTime.tryParse(json['lastWorkoutAt'] as String? ?? ''),
      insights: _uniqueInsights(
        ((json['insights'] as List<dynamic>?) ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(InsightModel.fromJson),
      ),
    );
  }
}

/// Daily rule runs can store the same insight several times; keep one per
/// title so the UI never shows duplicates.
List<InsightModel> _uniqueInsights(Iterable<InsightModel> items) {
  final seen = <String>{};
  return [
    for (final item in items)
      if (seen.add(item.title)) item,
  ];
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
