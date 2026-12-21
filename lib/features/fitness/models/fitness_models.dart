import '../../workout/models/workout_models.dart';

/// Fitness-only view returned by `/api/fitness/overview`.
class FitnessCatalog {
  const FitnessCatalog({
    this.plans = const [],
    this.bodyProfile,
    this.completed = 0,
    this.planned = 0,
    this.totalExercises = 0,
    this.intervalExercises = 0,
    this.totalWorkSeconds = 0,
    this.estimatedCalories = 0,
  });

  final List<WorkoutPlanModel> plans;
  final BodyProfileModel? bodyProfile;
  final int completed;
  final int planned;
  final int totalExercises;
  final int intervalExercises;
  final int totalWorkSeconds;
  final int estimatedCalories;

  factory FitnessCatalog.fromJson(Map<String, dynamic> json) {
    final plans = json['plans'];
    final profile = json['bodyProfile'];
    return FitnessCatalog(
      plans: plans is List
          ? plans
                .whereType<Map<String, dynamic>>()
                .map(WorkoutPlanModel.fromJson)
                .toList(growable: false)
          : const [],
      bodyProfile: profile is Map<String, dynamic>
          ? BodyProfileModel.fromJson(profile)
          : null,
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      planned: (json['planned'] as num?)?.toInt() ?? 0,
      totalExercises: (json['totalExercises'] as num?)?.toInt() ?? 0,
      intervalExercises: (json['intervalExercises'] as num?)?.toInt() ?? 0,
      totalWorkSeconds: (json['totalWorkSeconds'] as num?)?.toInt() ?? 0,
      estimatedCalories: (json['estimatedCalories'] as num?)?.toInt() ?? 0,
    );
  }
}
