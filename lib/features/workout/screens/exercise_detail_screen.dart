import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/features/workout/workout_labels.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Everything the catalog knows about one exercise: target muscles,
/// equipment, difficulty, how to perform it, coaching tips, dose, and MET.
class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});

  final ExerciseModel exercise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EntityDetailScreen(
      title: exercise.name,
      sections: [
        DetailSection(
          title: l10n.workoutExerciseDetail,
          items: [
            DetailItem(
              label: l10n.workoutCategory,
              value: workoutCategoryLabel(exercise.category, l10n),
              icon: Icons.category_outlined,
            ),
            DetailItem(
              label: l10n.workoutDifficulty,
              value: workoutDifficultyLabel(exercise.difficulty, l10n),
              icon: Icons.speed,
            ),
            if (exercise.primaryMuscles.isNotEmpty)
              DetailItem(
                label: l10n.workoutMuscles,
                value: exercise.primaryMuscles,
                icon: Icons.accessibility_new,
              ),
            if (exercise.equipment.isNotEmpty)
              DetailItem(
                label: l10n.workoutEquipment,
                value: exercise.equipment,
                icon: Icons.fitness_center,
              ),
          ],
        ),
        if (exercise.instructions.isNotEmpty)
          DetailSection(
            title: l10n.workoutInstructions,
            text: exercise.instructions,
          ),
        if (exercise.tips.isNotEmpty)
          DetailSection(title: l10n.workoutTips, text: exercise.tips),
        if (exercise.steps.isNotEmpty)
          DetailSection(
            title: l10n.workoutSteps,
            text: exercise.steps.join('\n'),
          ),
        DetailSection(
          title: l10n.duration,
          text: l10n.workoutEstimateNote,
          items: [
            DetailItem(
              label: l10n.workoutEstimatedMinutes,
              value: '${exercise.estimatedMinutes} ${l10n.minutes}',
            ),
            DetailItem(
              label: l10n.workoutEstimatedCalories,
              value:
                  '${exercise.estimatedCalories.toStringAsFixed(0)} '
                  '${l10n.kcalUnit}',
            ),
            DetailItem(label: l10n.workoutSetsLabel, value: '${exercise.sets}'),
            DetailItem(
              label: l10n.workoutRepsLabel,
              value: exercise.durationSeconds != null
                  ? '${exercise.durationSeconds} s'
                  : '${exercise.repetitions}',
            ),
            DetailItem(
              label: l10n.workoutRestLabel,
              value: '${exercise.restSeconds} s',
            ),
            if (exercise.metValue != null)
              DetailItem(
                label: l10n.workoutMetLabel,
                value: exercise.metValue!.toStringAsFixed(1),
              ),
          ],
        ),
      ],
    );
  }
}
