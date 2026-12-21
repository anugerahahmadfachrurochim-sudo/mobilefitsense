import 'package:mobile/localization/app_localizations.dart';

/// Localized label for a backend workout category id.
String workoutCategoryLabel(String category, AppLocalizations l10n) =>
    switch (category) {
      'gym' => l10n.workoutCategoryGym,
      'fitness' => l10n.workoutCategoryFitness,
      'workout' || 'home' => l10n.workoutCategoryHome,
      'cardio' => l10n.workoutCategoryCardio,
      'core' => l10n.workoutCategoryCore,
      _ => l10n.workoutCategoryGeneral,
    };

/// Localized label for a backend difficulty id.
String workoutDifficultyLabel(String difficulty, AppLocalizations l10n) =>
    switch (difficulty) {
      'intermediate' => l10n.workoutDifficultyIntermediate,
      'advanced' => l10n.workoutDifficultyAdvanced,
      _ => l10n.workoutDifficultyBeginner,
    };
