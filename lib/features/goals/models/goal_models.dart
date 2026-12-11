class FitnessGoals {
  const FitnessGoals({
    this.dailyCalorieTarget = 2000,
    this.dailyActiveMinutes = 30,
    this.dailyStepTarget = 8000,
    this.weeklyWorkoutTarget = 3,
    this.targetWeightKg,
    this.updatedAt,
  });

  final int dailyCalorieTarget;
  final int dailyActiveMinutes;
  final int dailyStepTarget;
  final int weeklyWorkoutTarget;
  final double? targetWeightKg;
  final DateTime? updatedAt;

  FitnessGoals copyWith({
    int? dailyCalorieTarget,
    int? dailyActiveMinutes,
    int? dailyStepTarget,
    int? weeklyWorkoutTarget,
    double? targetWeightKg,
    bool clearTargetWeight = false,
    DateTime? updatedAt,
  }) {
    return FitnessGoals(
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      dailyActiveMinutes: dailyActiveMinutes ?? this.dailyActiveMinutes,
      dailyStepTarget: dailyStepTarget ?? this.dailyStepTarget,
      weeklyWorkoutTarget: weeklyWorkoutTarget ?? this.weeklyWorkoutTarget,
      targetWeightKg: clearTargetWeight
          ? null
          : (targetWeightKg ?? this.targetWeightKg),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory FitnessGoals.fromJson(Map<String, dynamic> json) {
    return FitnessGoals(
      dailyCalorieTarget: (json['dailyCalorieTarget'] as num?)?.toInt() ?? 2000,
      dailyActiveMinutes: (json['dailyActiveMinutes'] as num?)?.toInt() ?? 30,
      dailyStepTarget: (json['dailyStepTarget'] as num?)?.toInt() ?? 8000,
      weeklyWorkoutTarget: (json['weeklyWorkoutTarget'] as num?)?.toInt() ?? 3,
      targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
    'dailyCalorieTarget': dailyCalorieTarget,
    'dailyActiveMinutes': dailyActiveMinutes,
    'dailyStepTarget': dailyStepTarget,
    'weeklyWorkoutTarget': weeklyWorkoutTarget,
    if (targetWeightKg != null) 'targetWeightKg': targetWeightKg,
  };
}
