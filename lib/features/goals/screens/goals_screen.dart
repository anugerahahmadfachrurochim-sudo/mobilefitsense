import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/error_state.dart';
import '../../../common/widgets/loading_skeleton.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/locale/reload_on_locale.dart';
import '../controllers/goals_controller.dart';
import '../models/goal_models.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, this.loader});

  final Future<FitnessGoals> Function()? loader;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen>
    with ReloadOnLocaleChange<GoalsScreen> {
  late final GoalsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GoalsController(loader: widget.loader);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldReloadForLocale(context)) _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save(FitnessGoals goals) async {
    final l10n = AppLocalizations.of(context);
    try {
      await _controller.save(goals);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.goalsSaved)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.goalsSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.goalsAndTargets))),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 72),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 72),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 72),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.loadFailedTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final goals = state.data;
          if (goals == null) return const SizedBox.shrink();
          return _GoalsForm(
            key: ValueKey(goals.toJson().toString()),
            goals: goals,
            saving: _controller.saving,
            onSave: _save,
          );
        },
      ),
    );
  }
}

class _GoalsForm extends StatefulWidget {
  const _GoalsForm({
    super.key,
    required this.goals,
    required this.saving,
    required this.onSave,
  });

  final FitnessGoals goals;
  final bool saving;
  final Future<void> Function(FitnessGoals) onSave;

  @override
  State<_GoalsForm> createState() => _GoalsFormState();
}

class _GoalsFormState extends State<_GoalsForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _calories;
  late final TextEditingController _activeMinutes;
  late final TextEditingController _steps;
  late final TextEditingController _workouts;
  late final TextEditingController _targetWeight;

  @override
  void initState() {
    super.initState();
    _calories = TextEditingController(
      text: '${widget.goals.dailyCalorieTarget}',
    );
    _activeMinutes = TextEditingController(
      text: '${widget.goals.dailyActiveMinutes}',
    );
    _steps = TextEditingController(text: '${widget.goals.dailyStepTarget}');
    _workouts = TextEditingController(
      text: '${widget.goals.weeklyWorkoutTarget}',
    );
    _targetWeight = TextEditingController(
      text: widget.goals.targetWeightKg?.toStringAsFixed(1) ?? '',
    );
  }

  @override
  void dispose() {
    _calories.dispose();
    _activeMinutes.dispose();
    _steps.dispose();
    _workouts.dispose();
    _targetWeight.dispose();
    super.dispose();
  }

  String? _validate(String? value, num min, num max) {
    final parsed = num.tryParse((value ?? '').trim());
    if (parsed == null) return AppLocalizations.of(context).invalidNumber;
    if (parsed < min || parsed > max) return '$min - $max';
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final target = _targetWeight.text.trim();
    await widget.onSave(
      FitnessGoals(
        dailyCalorieTarget: int.parse(_calories.text.trim()),
        dailyActiveMinutes: int.parse(_activeMinutes.text.trim()),
        dailyStepTarget: int.parse(_steps.text.trim()),
        weeklyWorkoutTarget: int.parse(_workouts.text.trim()),
        targetWeightKg: target.isEmpty ? null : double.parse(target),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.goalsSubtitle),
          const SizedBox(height: 16),
          TextFormField(
            controller: _calories,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.dailyCalorieTarget,
              prefixIcon: const Icon(Icons.local_fire_department_outlined),
              border: const OutlineInputBorder(),
            ),
            validator: (value) => _validate(value, 800, 6000),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _activeMinutes,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.dailyActiveMinutes,
              prefixIcon: const Icon(Icons.timer_outlined),
              border: const OutlineInputBorder(),
            ),
            validator: (value) => _validate(value, 0, 600),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _steps,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.dailyStepTarget,
              prefixIcon: const Icon(Icons.directions_walk),
              border: const OutlineInputBorder(),
            ),
            validator: (value) => _validate(value, 0, 100000),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _workouts,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.weeklyWorkoutTarget,
              prefixIcon: const Icon(Icons.fitness_center),
              border: const OutlineInputBorder(),
            ),
            validator: (value) => _validate(value, 0, 21),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _targetWeight,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.targetWeightLabel,
              helperText: l10n.optionalField,
              prefixIcon: const Icon(Icons.monitor_weight_outlined),
              border: const OutlineInputBorder(),
            ),
            validator: (value) {
              final text = (value ?? '').trim();
              if (text.isEmpty) return null;
              final parsed = double.tryParse(text);
              if (parsed == null) return l10n.invalidNumber;
              if (parsed < 20 || parsed > 300) return '20 - 300';
              return null;
            },
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: widget.saving ? null : _submit,
            icon: widget.saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(l10n.saveGoals),
          ),
        ],
      ),
    );
  }
}
