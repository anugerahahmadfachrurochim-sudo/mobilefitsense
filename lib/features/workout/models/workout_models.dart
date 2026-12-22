class ExerciseModel {
  const ExerciseModel({
    required this.id,
    required this.name,
    required this.instructions,
    required this.sets,
    required this.repetitions,
    this.durationSeconds,
    this.restSeconds = 60,
    this.category = 'strength',
    this.primaryMuscles = '',
    this.equipment = '',
    this.difficulty = 'beginner',
    this.tips = '',
    this.metValue,
    this.steps = const [],
    this.estimatedMinutes = 0,
    this.estimatedCalories = 0,
  });

  final String id;
  final String name;
  final String instructions;
  final int sets;
  final int repetitions;
  final int? durationSeconds;
  final int restSeconds;
  final String category;
  final String primaryMuscles;
  final String equipment;
  final String difficulty;
  final String tips;
  final double? metValue;

  /// Numbered how-to steps in the active language.
  final List<String> steps;

  /// Wall-clock estimate and calorie estimate from the backend, computed
  /// from the user's body weight.
  final int estimatedMinutes;
  final double estimatedCalories;

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      instructions: json['instructions'] as String? ?? '',
      sets: (json['sets'] as num?)?.toInt() ?? 0,
      repetitions: (json['repetitions'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt(),
      restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 60,
      category: json['category'] as String? ?? 'strength',
      primaryMuscles: json['primaryMuscles'] as String? ?? '',
      equipment: json['equipment'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? 'beginner',
      tips: json['tips'] as String? ?? '',
      metValue: (json['metValue'] as num?)?.toDouble(),
      steps: (json['steps'] as List<dynamic>?)
              ?.whereType<String>()
              .toList(growable: false) ??
          const [],
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 0,
      estimatedCalories: (json['estimatedCalories'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'instructions': instructions,
    'sets': sets,
    'repetitions': repetitions,
    if (durationSeconds != null) 'durationSeconds': durationSeconds,
    'restSeconds': restSeconds,
    'category': category,
    'primaryMuscles': primaryMuscles,
    'equipment': equipment,
    'difficulty': difficulty,
    'tips': tips,
    if (metValue != null) 'metValue': metValue,
    'steps': steps,
    'estimatedMinutes': estimatedMinutes,
    'estimatedCalories': estimatedCalories,
  };
}

class WorkoutPlanModel {
  const WorkoutPlanModel({
    required this.id,
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.exercises,
    this.level = 'beginner',
    this.isFeatured = false,
    this.category = 'general',
    this.focus = '',
    this.estimatedCalories = 0,
  });

  final String id;
  final String title;
  final String description;
  final int durationMinutes;
  final List<ExerciseModel> exercises;
  final String level;
  final bool isFeatured;
  final String category;
  final String focus;

  /// Sum of the exercise estimates, from the user's body weight.
  final int estimatedCalories;

  factory WorkoutPlanModel.fromJson(Map<String, dynamic> json) {
    final exercises = json['exercises'];
    return WorkoutPlanModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      exercises: exercises is List
          ? exercises
                .whereType<Map<String, dynamic>>()
                .map(ExerciseModel.fromJson)
                .toList(growable: false)
          : const [],
      level: json['level'] as String? ?? 'beginner',
      isFeatured: json['isFeatured'] as bool? ?? false,
      category: json['category'] as String? ?? 'general',
      focus: json['focus'] as String? ?? '',
      estimatedCalories: (json['estimatedCalories'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'durationMinutes': durationMinutes,
    'exercises': exercises.map((item) => item.toJson()).toList(),
    'level': level,
    'isFeatured': isFeatured,
    'category': category,
    'focus': focus,
    'estimatedCalories': estimatedCalories,
  };
}

class WorkoutSessionModel {
  const WorkoutSessionModel({
    required this.id,
    required this.planId,
    required this.planTitle,
    this.startedAt,
    this.completedAt,
    this.durationMinutes = 0,
    this.caloriesBurned = 0,
    this.notes,
  });

  final String id;
  final String planId;
  final String planTitle;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int durationMinutes;
  final double caloriesBurned;
  final String? notes;

  factory WorkoutSessionModel.fromJson(Map<String, dynamic> json) {
    return WorkoutSessionModel(
      id: json['id'] as String? ?? '',
      planId: json['planId'] as String? ?? '',
      planTitle: json['planTitle'] as String? ?? '',
      startedAt: DateTime.tryParse(json['startedAt'] as String? ?? ''),
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? ''),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      caloriesBurned: (json['caloriesBurned'] as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String?,
    );
  }
}

class WorkoutOverview {
  const WorkoutOverview({
    this.completed = 0,
    this.planned = 0,
    this.plans = const [],
    this.bodyProfile,
  });

  final int completed;
  final int planned;
  final List<WorkoutPlanModel> plans;
  final BodyProfileModel? bodyProfile;

  factory WorkoutOverview.fromJson(Map<String, dynamic> json) {
    final plans = json['plans'];
    final profile = json['bodyProfile'];
    return WorkoutOverview(
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      planned: (json['planned'] as num?)?.toInt() ?? 0,
      plans: plans is List
          ? plans
                .whereType<Map<String, dynamic>>()
                .map(WorkoutPlanModel.fromJson)
                .toList(growable: false)
          : const [],
      bodyProfile: profile is Map<String, dynamic>
          ? BodyProfileModel.fromJson(profile)
          : null,
    );
  }
}

/// Height/weight-derived numbers returned with the workout catalog.
class BodyProfileModel {
  const BodyProfileModel({
    this.heightCm,
    this.weightKg,
    this.bmi,
    this.bmiCategory,
    this.idealMinKg,
    this.idealMaxKg,
    this.goal,
    this.bmr,
    this.maintenanceCalories,
    this.recommendedCalories,
    this.proteinTargetG,
    this.maxHeartRate,
    this.waterTargetMl,
  });

  final double? heightCm;
  final double? weightKg;
  final double? bmi;
  final String? bmiCategory;
  final double? idealMinKg;
  final double? idealMaxKg;
  final int? bmr;
  final int? maxHeartRate;
  final int? waterTargetMl;

  /// Automatic goal id derived from BMI: `lose_weight`, `gain_weight`, or
  /// `build_muscle`.
  final String? goal;
  final int? maintenanceCalories;
  final int? recommendedCalories;
  final int? proteinTargetG;

  factory BodyProfileModel.fromJson(Map<String, dynamic> json) {
    return BodyProfileModel(
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      bmi: (json['bmi'] as num?)?.toDouble(),
      bmiCategory: json['bmiCategory'] as String?,
      idealMinKg: (json['idealMinKg'] as num?)?.toDouble(),
      idealMaxKg: (json['idealMaxKg'] as num?)?.toDouble(),
      goal: json['goal'] as String?,
      bmr: (json['bmr'] as num?)?.toInt(),
      maintenanceCalories: (json['maintenanceCalories'] as num?)?.toInt(),
      recommendedCalories: (json['recommendedCalories'] as num?)?.toInt(),
      proteinTargetG: (json['proteinTargetG'] as num?)?.toInt(),
      maxHeartRate: (json['maxHeartRate'] as num?)?.toInt(),
      waterTargetMl: (json['waterTargetMl'] as num?)?.toInt(),
    );
  }
}

class WorkoutSessionInput {
  const WorkoutSessionInput({
    required this.planId,
    required this.startedAt,
    required this.completedAt,
    this.caloriesBurned,
    this.notes,
  });

  final String planId;
  final DateTime startedAt;
  final DateTime completedAt;
  final double? caloriesBurned;
  final String? notes;

  Map<String, dynamic> toJson() => {
    'planId': planId,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'completedAt': completedAt.toUtc().toIso8601String(),
    if (caloriesBurned != null) 'caloriesBurned': caloriesBurned,
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes,
  };
}
