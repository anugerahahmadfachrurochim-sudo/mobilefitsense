import 'package:mobile/localization/app_localizations.dart';

/// Localized label for a backend workout category id.
String workoutCategoryLabel(String category, AppLocalizations l10n) =>
    switch (category) {
      'gym' => l10n.gymTitle,
      'fitness' => l10n.fitnessTitle,
      'workout' => l10n.workoutCategoryWorkout,
      'home' => l10n.workoutCategoryHome,
      'cardio' => l10n.workoutCategoryCardio,
      'core' => l10n.workoutCategoryCore,
      _ => l10n.workoutCategoryGeneral,
    };

/// Localized label for the automatic goal derived from BMI.
String workoutGoalLabel(String? goal, AppLocalizations l10n) => switch (goal) {
  'lose_weight' => l10n.workoutGoalLoseWeight,
  'gain_weight' => l10n.workoutGoalGainWeight,
  'build_muscle' => l10n.workoutGoalBuildMuscle,
  _ => l10n.workoutGoalUnknown,
};

/// Localized label for a backend BMI category id.
String bmiCategoryLabel(String? category, AppLocalizations l10n) =>
    switch (category) {
      'underweight' => l10n.riskLow,
      'ideal' => l10n.statusGood,
      'overweight' => l10n.statusAttention,
      'obese' => l10n.statusWarning,
      _ => '',
    };

/// Localized label for a backend difficulty id.
String workoutDifficultyLabel(String difficulty, AppLocalizations l10n) =>
    switch (difficulty) {
      'intermediate' => l10n.workoutDifficultyIntermediate,
      'advanced' => l10n.workoutDifficultyAdvanced,
      _ => l10n.workoutDifficultyBeginner,
    };
