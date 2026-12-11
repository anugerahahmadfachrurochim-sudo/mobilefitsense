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
    this.days = const [],
  });

  final int consistencyPercent;
  final int completedWorkouts;
  final double caloriesBurned;
  final int activeDays;
  final List<ProgressDay> days;

  factory ProgressOverview.fromJson(Map<String, dynamic> json) {
    final days = json['days'];
    return ProgressOverview(
      consistencyPercent: (json['consistencyPercent'] as num?)?.toInt() ?? 0,
      completedWorkouts: (json['completedWorkouts'] as num?)?.toInt() ?? 0,
      caloriesBurned: (json['caloriesBurned'] as num?)?.toDouble() ?? 0,
      activeDays: (json['activeDays'] as num?)?.toInt() ?? 0,
      days: days is List
          ? days
                .whereType<Map<String, dynamic>>()
                .map(ProgressDay.fromJson)
                .toList(growable: false)
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'consistencyPercent': consistencyPercent,
    'completedWorkouts': completedWorkouts,
    'caloriesBurned': caloriesBurned,
    'activeDays': activeDays,
    'days': days.map((item) => item.toJson()).toList(),
  };
}
