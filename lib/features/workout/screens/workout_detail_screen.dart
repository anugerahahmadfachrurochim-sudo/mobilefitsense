import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/data/models/cached_result.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Workout checklist that actually records the finished session through the
/// workout repository (queued offline when the network is down).
class WorkoutDetailScreen extends StatefulWidget {
  const WorkoutDetailScreen({super.key, this.saver});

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

  Future<void> _markComplete() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final exercises = [
      l10n.bodyweightSquat,
      l10n.dumbbellPress,
      l10n.mountainClimbers,
    ];
    final input = WorkoutSessionInput(
      planId: 'plan-beginner-full-body',
      startedAt: _startedAt,
      completedAt: DateTime.now(),
      notes:
          'Completed: '
          '${[for (final index in _completed.toList()..sort()) exercises[index]].join(', ')}',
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
    final exercises = [
      (name: l10n.bodyweightSquat, detail: l10n.exerciseSetsReps(3, 12)),
      (name: l10n.dumbbellPress, detail: l10n.exerciseSetsReps(3, 10)),
      (name: l10n.mountainClimbers, detail: l10n.exerciseSetsSeconds(3, 30)),
    ];
    final allDone = _completed.length == exercises.length;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.workoutDetail)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          Text(
            l10n.fullBodyStrength,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '32 ${l10n.minutes} • ${exercises.length} ${l10n.exercises}',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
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
