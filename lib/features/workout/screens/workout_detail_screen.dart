import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/data/models/cached_result.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Workout checklist for one plan. Records the finished session through the
/// workout repository (queued offline when the network is down).
class WorkoutDetailScreen extends StatefulWidget {
  const WorkoutDetailScreen({super.key, required this.plan, this.saver});

  /// Plan loaded from the backend. The screen never invents a plan.
  final WorkoutPlanModel plan;

  /// Optional save hook for tests; production resolves the repository from
  /// [AppBindingsScope].
  final Future<WriteResult> Function(WorkoutSessionInput input)? saver;

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  final _completed = <int>{};
  final _startedAt = DateTime.now();
  bool _saving = false;

  Future<void> _markComplete(List<String> exerciseNames) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final input = WorkoutSessionInput(
      planId: widget.plan.id,
      startedAt: _startedAt,
      completedAt: DateTime.now(),
      notes:
          'Completed: '
          '${[for (final index in _completed.toList()..sort()) exerciseNames[index]].join(', ')}',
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plan = widget.plan;
    final exercises = [
      for (final exercise in plan.exercises)
        (
          name: exercise.name,
          detail: exercise.durationSeconds != null
              ? l10n.exerciseSetsSeconds(
                  exercise.sets,
                  exercise.durationSeconds!,
                )
              : l10n.exerciseSetsReps(exercise.sets, exercise.repetitions),
        ),
    ];
    if (exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.workoutDetail)),
        body: FitSenseEmptyState(
          icon: Icons.fitness_center_outlined,
          title: plan.title,
          message: l10n.noExercises,
        ),
      );
    }
    final names = [for (final exercise in exercises) exercise.name];
    final allDone = _completed.length == exercises.length;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.workoutDetail)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          Text(
            plan.title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '${plan.durationMinutes} ${l10n.minutes} • ${exercises.length} ${l10n.exercises}',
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
          const SizedBox(height: 22),
          LinearProgressIndicator(
            value: _completed.length / exercises.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 26),
          ...exercises.indexed.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ExerciseChecklistTile(
                key: ValueKey(item.$1),
                title: item.$2.name,
                detail: item.$2.detail,
                complete: _completed.contains(item.$1),
                completeLabel: l10n.completedExercise,
                markLabel: l10n.markComplete,
                onChanged: (value) {
                  setState(() {
                    if (value) {
                      _completed.add(item.$1);
                    } else {
                      _completed.remove(item.$1);
                    }
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: allDone && !_saving ? () => _markComplete(names) : null,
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

class _ExerciseChecklistTile extends StatelessWidget {
  const _ExerciseChecklistTile({
    super.key,
    required this.title,
    required this.detail,
    required this.complete,
    required this.completeLabel,
    required this.markLabel,
    required this.onChanged,
  });

  final String title;
  final String detail;
  final bool complete;
  final String completeLabel;
  final String markLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: CheckboxListTile(
        value: complete,
        onChanged: (value) => onChanged(value ?? false),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(complete ? completeLabel : '$detail • $markLabel'),
        controlAffinity: ListTileControlAffinity.leading,
      ),
    );
  }
}
