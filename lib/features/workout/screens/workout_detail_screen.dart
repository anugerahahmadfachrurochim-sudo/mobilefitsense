import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

class WorkoutDetailScreen extends StatefulWidget {
  const WorkoutDetailScreen({super.key});

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  final _completed = <int>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exercises = [
      (name: l10n.bodyweightSquat, detail: l10n.exerciseSetsReps(3, 12)),
      (name: l10n.dumbbellPress, detail: l10n.exerciseSetsReps(3, 10)),
      (name: l10n.mountainClimbers, detail: l10n.exerciseSetsSeconds(3, 30)),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.workoutDetail)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          Text(
            l10n.fullBodyStrength,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w600),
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
            (item) => _ExerciseChecklistTile(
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
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _completed.length == exercises.length ? () {} : null,
            icon: const Icon(Icons.check_circle_outline),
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
