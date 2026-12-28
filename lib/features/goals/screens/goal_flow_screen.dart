import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../router/app_router.dart';
import '../../../router/route_arguments.dart';
import '../../../router/route_names.dart';
import '../../../localization/app_localizations.dart';
import '../models/goal_plan_models.dart';
import '../../body_assessment/models/adaptive_goal_models.dart';
import '../../body_assessment/services/adaptive_goal_service.dart';
import '../../body_metrics/models/body_metric_models.dart';
import '../../personalization/models/profile_models.dart';

import '../../../common/widgets/workout_training_card.dart';
import '../../../common/widgets/gym_training_card.dart';

class GoalFlowScreen extends StatefulWidget {
  const GoalFlowScreen({
    super.key,
    required this.goal,
    this.loader,
    this.onStepChanged,
  });

  final String goal;
  final Future<GoalPlanModel> Function()? loader;
  final Future<GoalPlanModel> Function(String stepId, bool completed)?
  onStepChanged;

  @override
  State<GoalFlowScreen> createState() => _GoalFlowScreenState();
}

class _GoalFlowScreenState extends State<GoalFlowScreen> {
  late Future<GoalPlanModel> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<GoalPlanModel> _load() {
    return widget.loader?.call() ??
        AppBindings.production().goalPlanRepository.getPlan(widget.goal);
  }

  void _retry() {
    final nextFuture = _load();
    setState(() {
      _future = nextFuture;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_title(l10n, widget.goal))),
      body: FutureBuilder<GoalPlanModel>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _MessageState(
              title: l10n.goalPlanLoadFailedTitle,
              message: l10n.goalPlanLoadFailedMessage,
              action: l10n.goalPlanRetry,
              onPressed: _retry,
            );
          }
          final plan = snapshot.data;
          if (plan == null) {
            return _MessageState(
              title: l10n.goalPlanNoPlanTitle,
              message: l10n.goalPlanNoPlanMessage,
              action: l10n.goalPlanRetry,
              onPressed: _retry,
            );
          }
          return _PlanContent(plan: plan, onStepChanged: widget.onStepChanged);
        },
      ),
    );
  }

  String _title(AppLocalizations l10n, String goal) {
    switch (goal) {
      case 'gain_weight':
        return l10n.goalPlanGainWeight;
      case 'gain_muscle':
        return l10n.goalPlanGainMuscle;
      case 'lose_weight':
        return l10n.goalPlanLoseWeight;
      default:
        return l10n.goalPlanProgramTitle;
    }
  }
}

class _PlanContent extends StatefulWidget {
  const _PlanContent({required this.plan, this.onStepChanged});

  final GoalPlanModel plan;
  final Future<GoalPlanModel> Function(String stepId, bool completed)?
  onStepChanged;

  @override
  State<_PlanContent> createState() => _PlanContentState();
}

class _PlanContentState extends State<_PlanContent> {
  late GoalPlanModel _plan;
  String? _savingStep;
  bool? _localProfileComplete; // null = unknown (no scope / not checked yet)

  @override
  void initState() {
    super.initState();
    _plan = widget.plan;
    _checkLocalProfile();
  }

  Future<void> _checkLocalProfile() async {
    try {
      final scope = AppBindingsScope.maybeOf(context);
      if (scope == null) return; // keep null -> fall back to plan flag
      final complete = await scope.hasCompleteBodyProfile();
      if (mounted) setState(() => _localProfileComplete = complete);
    } catch (_) {
      // unknown -> fall back to plan flag
    }
  }

  Future<void> _toggle(GoalStepModel step, bool? value) async {
    final completed = value ?? false;
    final callback =
        widget.onStepChanged ??
        (stepId, isCompleted) =>
            AppBindings.production().goalPlanRepository.updateStep(
              goal: _plan.goal,
              stepId: stepId,
              completed: isCompleted,
            );
    setState(() => _savingStep = step.id);
    try {
      final next = await callback(step.id, completed);
      if (mounted) setState(() => _plan = next);
    } finally {
      if (mounted) setState(() => _savingStep = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Text(plan.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(plan.summary),
        const SizedBox(height: 16),
        _BodyIntelligencePanel(goal: plan.goal),
        const SizedBox(height: 16),
        if (!plan.profileComplete && (_localProfileComplete != true))
           Card(
             color: Theme.of(context).colorScheme.errorContainer,
             child: ListTile(
               leading: const Icon(Icons.info_outline),
               title: Text(l10n.goalPlanCompleteProfile),
               subtitle: Text(l10n.goalPlanCompleteProfileMessage),
               trailing: TextButton(
                 onPressed: () =>
                     AppRouter.open(context, RouteNames.editProfile),
                 child: Text(l10n.goalPlanCompleteProfileAction),
               ),
               onTap: () => AppRouter.open(context, RouteNames.editProfile),
             ),
           ),
        if (plan.safetyNotices.isNotEmpty) ...[
          const SizedBox(height: 12),
          _SectionCard(
            title: l10n.goalPlanSafety,
            icon: Icons.health_and_safety_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: plan.safetyNotices
                  .map(
                    (notice) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('• $notice'),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        ],
        const SizedBox(height: 12),
        _MetricsCard(plan: plan),
        const SizedBox(height: 12),
        _SectionCard(
          title: l10n.goalPlanTraining,
          icon: Icons.fitness_center_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.goalPlanTrainingFocus(plan.training.category)),
              const SizedBox(height: 6),
              for (final guidance in plan.training.guidance)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('• $guidance'),
                ),
              const SizedBox(height: 12),
              Text(l10n.trainingChooseMode, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              WorkoutTrainingCard(
                title: 'Workout',
                subtitle: l10n.trainingWorkoutSubtitle,
                badge: plan.goal == 'lose_weight' ? l10n.badgeRecommended : null,
                highlights: [
                  if (plan.goal == 'lose_weight') l10n.highlightFatBurn,
                  if (plan.goal == 'gain_weight') l10n.highlightLightCardio,
                  if (plan.goal == 'gain_muscle') l10n.highlightEndurance,
                  l10n.highlightNoEquipment,
                ],
                onTap: () => AppRouter.open(context, RouteNames.workout),
              ),
              const SizedBox(height: 8),
              GymTrainingCard(
                title: 'Gym',
                subtitle: l10n.trainingGymSubtitle,
                badge: (plan.goal == 'gain_muscle' || plan.goal == 'gain_weight') ? l10n.badgeRecommended : null,
                highlights: [
                  if (plan.goal == 'gain_muscle') l10n.highlightHypertrophy,
                  if (plan.goal == 'gain_weight') l10n.highlightStrength,
                  if (plan.goal == 'lose_weight') l10n.highlightStrengthBurn,
                  l10n.highlightEquipment,
                ],
                onTap: () => AppRouter.open(context, RouteNames.gym),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => AppRouter.open(context, RouteNames.nutrition),
                icon: const Icon(Icons.restaurant_outlined),
                label: Text(l10n.goalPlanOpenNutrition),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: l10n.goalPlanTutorialSteps,
          icon: Icons.menu_book_outlined,
          child: Column(
            children: plan.steps
                .map(
                  (step) => ListTile(
                    key: ValueKey('goal-step-${step.id}'),
                    contentPadding: EdgeInsets.zero,
                    onTap: () => AppRouter.open(
                      context,
                      step.route.isEmpty
                          ? RouteNames.goalStep(
                              plan.goal,
                              step.id.split('-').last,
                            )
                          : step.route,
                      arguments: RouteArguments(
                        goal: plan.goal,
                        stepId: step.id,
                      ),
                    ),
                    leading: Checkbox(
                      value: step.completed,
                      onChanged: _savingStep == null
                          ? (value) => _toggle(step, value)
                          : null,
                    ),
                    title: Text('${step.order}. ${step.title}'),
                    subtitle: Text(
                      '${step.description}\n${step.estimatedMinutes} ${l10n.goalPlanMinutes} · ${l10n.goalPlanOpenTutorial}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                )
                .toList(growable: false),
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: l10n.goalPlanExplainability,
          icon: Icons.insights_outlined,
          child: Text(
            l10n.goalPlanConfidenceModel(
              confidence: '${(plan.confidence * 100).round()}',
              model: plan.modelVersion,
              rules: plan.ruleVersion,
              limitations: plan.limitations.join(' '),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricsCard extends StatelessWidget {
  const _MetricsCard({required this.plan});

  final GoalPlanModel plan;

  @override
  Widget build(BuildContext context) {
    final nutrition = plan.nutrition;
    final progress = plan.progress;
    final l10n = AppLocalizations.of(context);
    return _SectionCard(
      title: l10n.goalPlanYourMetrics,
      icon: Icons.monitor_weight_outlined,
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          _Metric(
            label: l10n.goalPlanCalories,
            value: _number(
              nutrition.calorieTarget,
              l10n.goalPlanKcalUnit,
              l10n,
            ),
          ),
          _Metric(
            label: l10n.goalPlanProtein,
            value: _number(
              nutrition.proteinTargetG,
              l10n.goalPlanGramsUnit,
              l10n,
            ),
          ),
          _Metric(
            label: l10n.goalPlanWater,
            value: _number(nutrition.waterTargetMl, l10n.goalPlanMlUnit, l10n),
          ),
          _Metric(
            label: l10n.goalPlanProgress,
            value: '${progress.completionPercent.round()}%',
          ),
          if (progress.currentWeightKg != null)
            _Metric(
              label: l10n.goalPlanCurrentWeight,
              value: '${progress.currentWeightKg!.toStringAsFixed(1)} kg',
            ),
        ],
      ),
    );
  }

  String _number(int? value, String unit, AppLocalizations l10n) =>
      value == null ? l10n.goalPlanNotAvailable : '$value $unit';
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: Semantics(
        label: '$label: $value',
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(label), const SizedBox(height: 4), Text(value)],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.title,
    required this.message,
    required this.action,
    required this.onPressed,
  });

  final String title;
  final String message;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onPressed, child: Text(action)),
          ],
        ),
      ),
    );
  }
}

class _BodyIntelligencePanel extends StatefulWidget {
  const _BodyIntelligencePanel({required this.goal});
  final String goal;
  @override
  State<_BodyIntelligencePanel> createState() => _BodyIntelligencePanelState();
}

class _BodyIntelligencePanelState extends State<_BodyIntelligencePanel> {
  AdaptiveGoalRecommendation? _rec;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _load();
  }

  Future<void> _load() async {
    try {
      final scope = AppBindingsScope.maybeOf(context);
      if (scope == null) return;
      final l10n = AppLocalizations.of(context);

      BodyProfile? bodyProfile;
      try {
        bodyProfile = await scope.bodyProfileRepository.get();
      } catch (_) {}
      BodyMetric? metric;
      try {
        final items = await scope.bodyMetricsRepository.list();
        metric = AdaptiveGoalService.pickLatestMetric(items);
      } catch (_) {}
      ProfileDraft? canonical;
      try {
        final cached = await scope.personalizationRepository.getProfileCached();
        canonical = cached.data;
      } catch (_) {}

      if (!mounted) return;
      final effective = AdaptiveGoalService.resolveEffective(
        bodyProfile: bodyProfile,
        latestMetric: metric,
        canonicalProfile: canonical,
      );
      final rec = await AdaptiveGoalService.recommendWithIntelligence(
        profile: effective.profile,
        latestMetric: effective.latestMetric,
        intelligenceRepository: scope.healthIntelligenceRepository,
        l10n: l10n,
      );
      if (mounted) setState(() => _rec = rec);
    } catch (_) {}
  }

  String _goalLabel(AppLocalizations l10n, String? goal) => switch (goal) {
        'gain_weight' => l10n.goalPlanGainWeight,
        'gain_muscle' => l10n.goalPlanGainMuscle,
        'lose_weight' => l10n.goalPlanLoseWeight,
        _ => l10n.adaptiveGoalMissingData,
      };

  @override
  Widget build(BuildContext context) {
    final rec = _rec;
    if (rec == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final routine = rec.routine;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.auto_awesome, color: scheme.primary, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.adaptiveGoalTitle, style: Theme.of(context).textTheme.titleMedium)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: rec.isMlDriven ? scheme.primaryContainer : scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
              child: Text(rec.isMlDriven ? 'AI/ML' : (l10n.locale.languageCode == 'en' ? 'Rules' : 'Aturan'), style: TextStyle(fontSize: 10, color: rec.isMlDriven ? scheme.onPrimaryContainer : scheme.onSurfaceVariant)),
            ),
          ]),
          const SizedBox(height: 6),
          Text(l10n.aiPersonalizedSubtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Text(_goalLabel(l10n, rec.goal), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text('${l10n.adaptiveGoalConfidence}: ${rec.confidencePercentage}'),
          if (rec.scores.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: rec.scores.entries.map((e) => _ScoreChip(label: _goalLabel(l10n, e.key), value: '${(e.value * 100).round()}%')).toList()),
          ],
          if (rec.reasons.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final r in rec.reasons)
              Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $r', style: const TextStyle(fontSize: 12))),
          ],
          if (rec.measurements.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(l10n.bodyDataUsedAi,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 6),
            for (final e in rec.measurements.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(children: [Expanded(child: Text(e.key, style: const TextStyle(fontSize: 12))), Text(e.value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))]),
              ),
          ],
          if (routine != null) ...[
            const SizedBox(height: 10),
            Text(l10n.adaptiveGoalRoutineTitle, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 4),
            Text('${l10n.adaptiveGoalRoutinePerDay(routine.sessionsPerDay)} • ${l10n.adaptiveGoalRoutinePerWeek(routine.sessionsPerWeek)} • ${l10n.adaptiveGoalRoutineMinutes(routine.minutesPerSession)}', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 2),
            Text('${l10n.adaptiveGoalRoutineRest(routine.restDaysPerWeek)} • ${l10n.adaptiveGoalRoutineFocus}: ${l10n.adaptiveGoalRoutineFocusLabel(routine.focus)}', style: const TextStyle(fontSize: 12)),
          ],
          if (rec.healthRisks.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(l10n.adaptiveGoalHealthRisksTitle, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 4),
            Wrap(spacing: 6, runSpacing: 6, children: rec.healthRisks.map((r) => Chip(visualDensity: VisualDensity.compact, label: Text(l10n.adaptiveGoalRiskLabel(r.key), style: const TextStyle(fontSize: 11)), backgroundColor: r.level == 'high' ? scheme.errorContainer : scheme.secondaryContainer, side: BorderSide.none)).toList()),
          ],
          if (rec.actionSteps.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(l10n.adaptiveGoalActionStepsTitle, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 4),
            for (final step in rec.actionSteps)
              Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• ${_goalActionLabel(step, l10n.locale.languageCode)}', style: const TextStyle(fontSize: 12))),
          ],
          if (rec.missingFields.isNotEmpty) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => AppRouter.open(context, RouteNames.bodyMetrics),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.adaptiveGoalCompleteProfile),
            ),
          ],
        ]),
      ),
    );
  }
}


String _goalActionLabel(AdaptiveGoalActionStep step, String lang) {
  final en = lang == 'en';
  final p = step.params;
  switch (step.key) {
    case 'routine_schedule':
      final parts = p.split('|');
      if (parts.length == 3) {
        return en
            ? 'Routine: ${parts[0]}x/day, ${parts[1]} days/week, ${parts[2]} min/session'
            : 'Rutinitas: ${parts[0]}x/hari, ${parts[1]} hari/minggu, ${parts[2]} menit/sesi';
      }
      return en ? 'Follow the recommended routine' : 'Ikuti rutinitas yang direkomendasikan';
    case 'calorie_deficit':
      return en ? 'Maintain a safe calorie deficit (balanced portions)' : 'Jaga defisit kalori aman (porsi seimbang)';
    case 'cardio_strength_mix':
      return en ? 'Mix cardio with strength training' : 'Gabungkan kardio dengan latihan kekuatan';
    case 'daily_steps':
      return en ? 'Increase daily steps / active movement' : 'Tingkatkan langkah harian / gerak aktif';
    case 'low_impact_start':
      return en ? 'Start with low-impact sessions if needed' : 'Mulai dari sesi low-impact bila perlu';
    case 'sleep_hydration':
      return en ? 'Prioritize sleep and hydration' : 'Prioritaskan tidur dan hidrasi';
    case 'monitor_weekly':
      return en ? 'Monitor progress weekly and adjust gradually' : 'Pantau progres mingguan dan sesuaikan bertahap';
    case 'calorie_surplus':
      return en ? 'Add a safe calorie surplus (nutrient-dense foods)' : 'Tambah surplus kalori aman (makanan bergizi)';
    case 'strength_training':
      return en ? 'Do regular strength training' : 'Lakukan latihan kekuatan rutin';
    case 'protein_intake':
      return en ? 'Meet daily protein needs' : 'Penuhi kebutuhan protein harian';
    case 'strength_progressive':
      return en ? 'Progressive strength training (increase gradually)' : 'Latihan kekuatan progresif (naik bertahap)';
    case 'calorie_control':
      return en ? 'Control calories with balanced nutrition' : 'Kontrol kalori dengan nutrisi seimbang';
    default:
      final label = step.key.replaceAll('_', ' ');
      return p.isEmpty ? label : '$label ($p)';
  }
}
class _ScoreChip extends StatelessWidget {
  const _ScoreChip({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: colors.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)),
      child: Text('$label $value', style: const TextStyle(fontSize: 11)),
    );
  }
}
