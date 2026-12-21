import '../../workout/models/workout_models.dart';

/// Gym-only view of the workout overview returned by `/api/gym/overview`.
class GymCatalog {
  const GymCatalog({
    this.plans = const [],
    this.bodyProfile,
    this.completed = 0,
    this.planned = 0,
    this.totalExercises = 0,
    this.totalSets = 0,
    this.totalRepetitions = 0,
    this.equipment = const [],
    this.estimatedCalories = 0,
  });

  final List<WorkoutPlanModel> plans;
  final BodyProfileModel? bodyProfile;
  final int completed;
  final int planned;
  final int totalExercises;
  final int totalSets;
  final int totalRepetitions;
  final List<String> equipment;
  final int estimatedCalories;

  factory GymCatalog.fromJson(Map<String, dynamic> json) {
    final plans = json['plans'];
    final profile = json['bodyProfile'];
    final equipment = json['equipment'];
    return GymCatalog(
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
      totalSets: (json['totalSets'] as num?)?.toInt() ?? 0,
      totalRepetitions: (json['totalRepetitions'] as num?)?.toInt() ?? 0,
      equipment: equipment is List
          ? equipment.whereType<String>().toList(growable: false)
          : const [],
      estimatedCalories: (json['estimatedCalories'] as num?)?.toInt() ?? 0,
    );
  }
}
