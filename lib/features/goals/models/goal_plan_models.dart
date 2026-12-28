/// Dynamic goal slugs are validated by shape instead of a fixed template list
/// so ML-recommended programs for any sport can be rendered.
final _goalSlugPattern = RegExp(r'^[a-z0-9_\-]{2,64}$');

class GoalStepModel {
  const GoalStepModel({
    required this.id,
    required this.order,
    required this.title,
    required this.description,
    required this.instructions,
    required this.estimatedMinutes,
    required this.route,
    required this.completed,
  });

  final String id;
  final int order;
  final String title;
  final String description;
  final List<String> instructions;
  final int estimatedMinutes;
  final String route;
  final bool completed;

  factory GoalStepModel.fromJson(Map<String, dynamic> json) => GoalStepModel(
    id: json['id'] as String? ?? '',
    order: (json['order'] as num?)?.toInt() ?? 0,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    instructions:
        (json['instructions'] as List<dynamic>?)?.whereType<String>().toList(
          growable: false,
        ) ??
        const [],
    estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 0,
    route: json['route'] as String? ?? '',
    completed: json['completed'] as bool? ?? false,
  );
}

class GoalNutritionModel {
  const GoalNutritionModel({
    this.calorieTarget,
    this.calorieAdjustment,
    this.proteinTargetG,
    this.waterTargetMl,
    this.guidance = const [],
  });

  final int? calorieTarget;
  final int? calorieAdjustment;
  final int? proteinTargetG;
  final int? waterTargetMl;
  final List<String> guidance;

  factory GoalNutritionModel.fromJson(Map<String, dynamic> json) =>
      GoalNutritionModel(
        calorieTarget: (json['calorieTarget'] as num?)?.toInt(),
        calorieAdjustment: (json['calorieAdjustment'] as num?)?.toInt(),
        proteinTargetG: (json['proteinTargetG'] as num?)?.toInt(),
        waterTargetMl: (json['waterTargetMl'] as num?)?.toInt(),
        guidance:
            (json['guidance'] as List<dynamic>?)?.whereType<String>().toList(
              growable: false,
            ) ??
            const [],
      );
}

class GoalTrainingModel {
  const GoalTrainingModel({
    required this.category,
    this.planIds = const [],
    this.guidance = const [],
  });

  final String category;
  final List<String> planIds;
  final List<String> guidance;

  factory GoalTrainingModel.fromJson(Map<String, dynamic> json) =>
      GoalTrainingModel(
        category: json['category'] as String? ?? '',
        planIds:
            (json['planIds'] as List<dynamic>?)?.whereType<String>().toList(
              growable: false,
            ) ??
            const [],
        guidance:
            (json['guidance'] as List<dynamic>?)?.whereType<String>().toList(
              growable: false,
            ) ??
            const [],
      );
}

class GoalProgressModel {
  const GoalProgressModel({
    this.currentWeightKg,
    this.targetWeightKg,
    this.completionPercent = 0,
    this.weeklyChangeKg = 0,
    this.completedSteps = 0,
  });

  final double? currentWeightKg;
  final double? targetWeightKg;
  final double completionPercent;
  final double weeklyChangeKg;
  final int completedSteps;

  factory GoalProgressModel.fromJson(Map<String, dynamic> json) =>
      GoalProgressModel(
        currentWeightKg: (json['currentWeightKg'] as num?)?.toDouble(),
        targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble(),
        completionPercent: (json['completionPercent'] as num?)?.toDouble() ?? 0,
        weeklyChangeKg: (json['weeklyChangeKg'] as num?)?.toDouble() ?? 0,
        completedSteps: (json['completedSteps'] as num?)?.toInt() ?? 0,
      );
}

class GoalPlanModel {
  const GoalPlanModel({
    required this.goal,
    required this.goalLabel,
    required this.profileComplete,
    required this.title,
    required this.summary,
    required this.safetyNotices,
    required this.steps,
    required this.nutrition,
    required this.training,
    required this.progress,
    required this.confidence,
    required this.modelVersion,
    required this.ruleVersion,
    required this.limitations,
  });

  final String goal;
  final String goalLabel;
  final bool profileComplete;
  final String title;
  final String summary;
  final List<String> safetyNotices;
  final List<GoalStepModel> steps;
  final GoalNutritionModel nutrition;
  final GoalTrainingModel training;
  final GoalProgressModel progress;
  final double confidence;
  final String modelVersion;
  final String ruleVersion;
  final List<String> limitations;

  factory GoalPlanModel.fromJson(Map<String, dynamic> json) {
    final goal = json['goal'] as String?;
    if (goal == null || !_goalSlugPattern.hasMatch(goal)) {
      throw const FormatException('Unsupported goal');
    }
    final rawSteps = json['steps'];
    return GoalPlanModel(
      goal: goal,
      goalLabel: json['goalLabel'] as String? ?? '',
      profileComplete: json['profileComplete'] as bool? ?? false,
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      safetyNotices:
          (json['safetyNotices'] as List<dynamic>?)?.whereType<String>().toList(
            growable: false,
          ) ??
          const [],
      steps: rawSteps is List
          ? rawSteps
                .whereType<Map<String, dynamic>>()
                .map(GoalStepModel.fromJson)
                .toList(growable: false)
          : const [],
      nutrition: GoalNutritionModel.fromJson(
        (json['nutrition'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      training: GoalTrainingModel.fromJson(
        (json['training'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      progress: GoalProgressModel.fromJson(
        (json['progress'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
      modelVersion: json['modelVersion'] as String? ?? '',
      ruleVersion: json['ruleVersion'] as String? ?? '',
      limitations:
          (json['limitations'] as List<dynamic>?)?.whereType<String>().toList(
            growable: false,
          ) ??
          const [],
    );
  }
}
