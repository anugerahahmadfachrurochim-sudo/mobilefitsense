import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/data/models/cached_result.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';

import 'fitness_exercise_detail_screen.dart';

/// Fitness plan checklist: interval header, every exercise with its work
/// time, and the finished-session save.
class FitnessDetailScreen extends StatefulWidget {
  const FitnessDetailScreen({super.key, required this.plan, this.saver});

  final WorkoutPlanModel plan;

  /// Optional save hook for tests; production resolves the repository from
  /// [AppBindingsScope].
  final Future<WriteResult> Function(WorkoutSessionInput input)? saver;

  @override
  State<FitnessDetailScreen> createState() => _FitnessDetailScreenState();
}

class _FitnessDetailScreenState extends State<FitnessDetailScreen> {
  final _completed = <int>{};
  final _startedAt = DateTime.now();
  bool _saving = false;

  int get _totalWorkSeconds {
    var seconds = 0;
    for (final exercise in widget.plan.exercises) {
      if (exercise.durationSeconds != null) {
        seconds += exercise.durationSeconds! * exercise.sets;
      }
    }
    return seconds;
  }

  Future<void> _markComplete() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final plan = widget.plan;
    final input = WorkoutSessionInput(
      planId: plan.id,
      startedAt: _startedAt,
      completedAt: DateTime.now(),
      notes:
          'Completed: '
          '${[for (final index in _completed.toList()..sort()) plan.exercises[index].name].join(', ')}',
    );
    final saver = widget.saver;
    final repository = saver == null
        ? AppBindingsScope.maybeOf(context)?.workoutRepository
        : null;
    if (saver == null && repository == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.workoutSaveFailed)));
      return;
    }
    setState(() => _saving = true);
    var saved = true;
    var queued = false;
    try {
      final result = saver != null
          ? await saver(input)
          : await repository!.saveSession(input);
      queued = result.queued;
    } catch (_) {
      saved = false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          !saved
              ? l10n.workoutSaveFailed
              : queued
              ? l10n.changesQueued
              : l10n.workoutSaved,
        ),
      ),
    );
    if (saved) Navigator.of(context).maybePop(true);
  }

  void _openExercise(ExerciseModel exercise) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FitnessExerciseDetailScreen(exercise: exercise),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plan = widget.plan;
    if (plan.exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(titleCase(l10n.fitnessTitle))),
        body: FitSenseEmptyState(
          icon: Icons.self_improvement,
          title: plan.title,
          message: l10n.noExercises,
        ),
      );
    }
    final allDone = _completed.length == plan.exercises.length;
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.fitnessTitle))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          Text(plan.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            '${plan.durationMinutes} ${l10n.minutes} • '
            '${plan.exercises.length} ${l10n.exercises}',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (plan.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              plan.description,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (plan.focus.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.my_location_outlined, size: 16),
                  label: Text(plan.focus),
                ),
              if (_totalWorkSeconds > 0)
                Chip(
                  avatar: const Icon(Icons.av_timer, size: 16),
                  label: Text(AppFormatters.duration(
                    Duration(seconds: _totalWorkSeconds),
                  )),
                ),
              if (plan.estimatedCalories > 0)
                Chip(
                  avatar: const Icon(
                    Icons.local_fire_department_outlined,
                    size: 16,
                  ),
                  label: Text('${plan.estimatedCalories} ${l10n.kcalUnit}'),
                ),
            ],
          ),
          const SizedBox(height: 22),
          LinearProgressIndicator(
            value: _completed.length / plan.exercises.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 26),
          for (final (index, exercise) in plan.exercises.indexed) ...[
            Card(
              child: CheckboxListTile(
                value: _completed.contains(index),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _completed.add(index);
                    } else {
                      _completed.remove(index);
                    }
                  });
                },
                title: Text(
                  exercise.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.durationSeconds != null
                          ? l10n.exerciseSetsSeconds(
                              exercise.sets,
                              exercise.durationSeconds!,
                            )
                          : l10n.exerciseSetsReps(
                              exercise.sets,
                              exercise.repetitions,
                            ),
                    ),
                    if (exercise.primaryMuscles.isNotEmpty)
                      Text(
                        exercise.primaryMuscles,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                secondary: IconButton(
                  tooltip: l10n.workoutExerciseDetail,
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => _openExercise(exercise),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: allDone && !_saving ? _markComplete : null,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline),
            label: Text(l10n.markComplete),
          ),
        ],
      ),
    );
  }
}
