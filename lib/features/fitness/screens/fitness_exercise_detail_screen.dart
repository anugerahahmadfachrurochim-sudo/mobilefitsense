import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Fitness exercise detail: interval dose, target muscles, equipment, steps,
/// coaching tips, MET, and the weight-based estimates.
class FitnessExerciseDetailScreen extends StatelessWidget {
  const FitnessExerciseDetailScreen({super.key, required this.exercise});

  final ExerciseModel exercise;

  int get _workSeconds =>
      (exercise.durationSeconds ?? 0) * (exercise.sets <= 0 ? 1 : exercise.sets);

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
              label: l10n.workoutDifficulty,
              value: exercise.difficulty,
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
        if (exercise.steps.isNotEmpty)
          DetailSection(
            title: l10n.workoutSteps,
            text: exercise.steps.join('\n'),
          ),
        if (exercise.instructions.isNotEmpty)
          DetailSection(
            title: l10n.workoutInstructions,
            text: exercise.instructions,
          ),
        if (exercise.tips.isNotEmpty)
          DetailSection(title: l10n.workoutTips, text: exercise.tips),
        DetailSection(
          title: l10n.duration,
          text: l10n.workoutEstimateNote,
          items: [
            DetailItem(
              label: l10n.workoutSetsLabel,
              value: '${exercise.sets}',
            ),
            DetailItem(
              label: l10n.workoutRepsLabel,
              value: exercise.durationSeconds != null
                  ? '${exercise.durationSeconds} s'
                  : '${exercise.repetitions}',
            ),
            if (_workSeconds > 0)
              DetailItem(
                label: l10n.fitnessIntervals,
                value: '$_workSeconds s',
              ),
            DetailItem(
              label: l10n.workoutRestLabel,
              value: '${exercise.restSeconds} s',
            ),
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
