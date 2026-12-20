import '../../../data/models/intelligence_result.dart';
import '../../activity/models/activity_models.dart';

class ProgressDay {
  const ProgressDay({
    required this.date,
    required this.activeMinutes,
    required this.caloriesBurned,
    required this.goalPercent,
  });

  final DateTime date;
  final int activeMinutes;
  final double caloriesBurned;
  final int goalPercent;

  factory ProgressDay.fromJson(Map<String, dynamic> json) {
    return ProgressDay(
      date:
          DateTime.tryParse(json['date'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      activeMinutes: (json['activeMinutes'] as num?)?.toInt() ?? 0,
      caloriesBurned: (json['caloriesBurned'] as num?)?.toDouble() ?? 0,
      goalPercent: (json['goalPercent'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'date': date.toUtc().toIso8601String(),
    'activeMinutes': activeMinutes,
    'caloriesBurned': caloriesBurned,
    'goalPercent': goalPercent,
  };
}

class ProgressOverview {
  const ProgressOverview({
    this.consistencyPercent = 0,
    this.completedWorkouts = 0,
    this.caloriesBurned = 0,
    this.activeDays = 0,
    this.activeMinutes = 0,
    this.totalSessions = 0,
    this.averageHeartRate,
    this.days = const [],
    this.activities = const [],
    this.intelligence,
  });

  final int consistencyPercent;
  final int completedWorkouts;
  final double caloriesBurned;
  final int activeDays;
  final int activeMinutes;
  final int totalSessions;
  final int? averageHeartRate;
  final List<ProgressDay> days;

  /// The real activity records behind the aggregates, newest first.
  final List<ActivityRecord> activities;

  /// ML envelope for the period (empty when the ML service was unavailable).
  final IntelligenceResult? intelligence;

  factory ProgressOverview.fromJson(Map<String, dynamic> json) {
    final days = json['days'];
    final activities = json['activities'];
    final intelligence = json['intelligence'];
    return ProgressOverview(
      consistencyPercent: (json['consistencyPercent'] as num?)?.toInt() ?? 0,
      completedWorkouts: (json['completedWorkouts'] as num?)?.toInt() ?? 0,
      caloriesBurned: (json['caloriesBurned'] as num?)?.toDouble() ?? 0,
      activeDays: (json['activeDays'] as num?)?.toInt() ?? 0,
      activeMinutes: (json['activeMinutes'] as num?)?.toInt() ?? 0,
      totalSessions: (json['totalSessions'] as num?)?.toInt() ?? 0,
      averageHeartRate: (json['averageHeartRate'] as num?)?.toInt(),
      days: days is List
          ? days
                .whereType<Map<String, dynamic>>()
                .map(ProgressDay.fromJson)
                .toList(growable: false)
          : const [],
      activities: activities is List
          ? activities
                .whereType<Map<String, dynamic>>()
                .map(ActivityRecord.fromJson)
                .toList(growable: false)
          : const [],
      intelligence: intelligence is Map<String, dynamic> &&
              intelligence.isNotEmpty
          ? IntelligenceResult.fromJson(intelligence)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'consistencyPercent': consistencyPercent,
    'completedWorkouts': completedWorkouts,
    'caloriesBurned': caloriesBurned,
    'activeDays': activeDays,
    'activeMinutes': activeMinutes,
    'totalSessions': totalSessions,
    if (averageHeartRate != null) 'averageHeartRate': averageHeartRate,
    'days': days.map((item) => item.toJson()).toList(),
    'activities': activities.map((item) => item.toJson()).toList(),
  };
}
