import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../localization/app_localizations.dart';
import '../../../router/app_router.dart';
import '../../../router/route_arguments.dart';
import '../../../router/route_names.dart';
import '../../goals/models/goal_plan_models.dart';

class GoalStepDetailScreen extends StatefulWidget {
  const GoalStepDetailScreen({
    super.key,
    required this.goal,
    required this.stepId,
    this.loader,
  });

  final String goal;
  final String stepId;
  final Future<GoalPlanModel> Function()? loader;

  @override
  State<GoalStepDetailScreen> createState() => _GoalStepDetailScreenState();
}

class _GoalStepDetailScreenState extends State<GoalStepDetailScreen> {
  Future<GoalPlanModel>? _future;
  bool? _completed;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _load();
  }

  Future<GoalPlanModel> _load() {
    if (widget.loader != null) return widget.loader!.call();
    final bindings = AppBindingsScope.maybeOf(context) ?? AppBindings.production();
    return bindings.goalPlanRepository.getPlan(widget.goal);
  }

  /// Updates the step through the same data source used for loading.
  ///
  /// When a loader is injected it owns the data source, so the updated
  /// plan is re-requested from it instead of the production repository.
  Future<GoalPlanModel> _updateStep(GoalStepModel step, bool completed) {
    if (widget.loader != null) {
      return widget.loader!.call();
    }
    final bindings = AppBindingsScope.maybeOf(context) ?? AppBindings.production();
    return bindings.goalPlanRepository.updateStep(
      goal: widget.goal,
      stepId: step.id,
      completed: completed,
    );
  }

  Future<void> _toggle(GoalStepModel step, bool? value) async {
    final completed = value ?? false;
    setState(() => _saving = true);
    try {
      final plan = await _updateStep(step, completed);
      if (mounted) {
        setState(() {
          _completed = plan.steps
              .firstWhere((candidate) => candidate.id == step.id)
              .completed;
          _future = Future.value(plan);
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).goalStepUnavailableMessage),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).goalStepAppBar)),
      body: FutureBuilder<GoalPlanModel>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return _StateMessage(
              title: AppLocalizations.of(context).goalStepUnavailableTitle,
              message: AppLocalizations.of(context).goalStepUnavailableMessage,
              onRetry: () {
                final nextFuture = _load();
                setState(() {
                  _future = nextFuture;
                });
              },
            );
          }
          final plan = snapshot.data!;
          final index = plan.steps.indexWhere(
            (step) => step.id == widget.stepId,
          );
          if (index < 0) {
            return _StateMessage(
              title: AppLocalizations.of(context).goalStepNotFoundTitle,
              message: AppLocalizations.of(context).goalStepNotFoundMessage,
            );
          }
          return _DetailContent(
            plan: plan,
            step: plan.steps[index],
            completed: _completed ?? plan.steps[index].completed,
            saving: _saving,
            onChanged: (value) => _toggle(plan.steps[index], value),
          );
        },
      ),
    );
  }
}

class GoalStepRouteScreen extends StatelessWidget {
  const GoalStepRouteScreen({super.key, required this.arguments});

  final RouteArguments arguments;

  @override
  Widget build(BuildContext context) {
    final goal = arguments.goal;
    final stepId = arguments.stepId;
    if (goal == null || stepId == null) {
      return _StateMessage(
        title: AppLocalizations.of(context).goalStepOpenFromListTitle,
        message: AppLocalizations.of(context).goalStepOpenFromListMessage,
      );
    }
    return GoalStepDetailScreen(goal: goal, stepId: stepId);
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.plan,
    required this.step,
    required this.completed,
    required this.saving,
    required this.onChanged,
  });

  final GoalPlanModel plan;
  final GoalStepModel step;
  final bool completed;
  final bool saving;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(
          '${step.order}. ${step.title}',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(plan.goalLabel, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined),
                const SizedBox(width: 10),
                Text('${step.estimatedMinutes} ${l10n.goalPlanMinutes}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _InfoCard(title: l10n.goalStepPurpose, child: Text(step.description)),
        const SizedBox(height: 12),
        _InfoCard(
          title: l10n.goalStepHowTo,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < step.instructions.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('${i + 1}. ${step.instructions[i]}'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: completed,
          onChanged: saving ? null : onChanged,
          title: Text(l10n.goalStepMarkComplete),
          subtitle: saving ? Text(l10n.goalStepSaving) : null,
        ),
        const SizedBox(height: 12),
        if (plan.safetyNotices.isNotEmpty)
          _InfoCard(
            title: l10n.goalStepSafety,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: plan.safetyNotices
                  .map(
                    (notice) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('• $notice'),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => AppRouter.open(context, RouteNames.recommendedGoal),
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(l10n.goalPlanOpenTrainingCatalog),
            ),
            OutlinedButton.icon(
              onPressed: () => AppRouter.open(context, RouteNames.nutrition),
              icon: const Icon(Icons.restaurant_outlined),
              label: Text(l10n.goalStepOpenNutrition),
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.title,
    required this.message,
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).goalStepRetry),
            ),
          ],
        ],
      ),
    ),
  );
}
