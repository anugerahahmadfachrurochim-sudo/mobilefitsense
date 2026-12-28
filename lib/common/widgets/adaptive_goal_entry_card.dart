import 'package:material_ui/material_ui.dart';

import '../../bindings/app_bindings.dart';
import '../../localization/app_localizations.dart';
import '../../router/app_router.dart';
import '../../router/route_names.dart';
import '../../features/body_metrics/models/body_metric_models.dart';
import '../../features/personalization/models/profile_models.dart';
import '../../features/body_assessment/models/adaptive_goal_models.dart';
import '../../features/body_assessment/services/adaptive_goal_service.dart';

/// Card showing an automatic ML/DL goal recommendation based on ALL user body data.
///
/// Loads body profile + latest body metric, sends them to the ML intelligence
/// service, and shows the recommended goal (gain weight / gain muscle / lose weight)
/// with confidence, reasons, and the full measurements used.
class AdaptiveGoalEntryCard extends StatefulWidget {
  const AdaptiveGoalEntryCard({
    super.key,
    this.loader,
    this.metricLoader,
    this.recommendationLoader,
  });

  /// Optional profile loader for tests; defaults to production repository.
  final Future<BodyProfile?> Function()? loader;
  /// Optional latest-metric loader for tests.
  final Future<BodyMetric?> Function()? metricLoader;
  /// Optional full recommendation loader for tests.
  final Future<AdaptiveGoalRecommendation> Function(BodyProfile profile, BodyMetric? metric)? recommendationLoader;

  @override
  State<AdaptiveGoalEntryCard> createState() => _AdaptiveGoalEntryCardState();
}

class _AdaptiveGoalEntryCardState extends State<AdaptiveGoalEntryCard> {
  late Future<_GoalData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void didUpdateWidget(covariant AdaptiveGoalEntryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loader != widget.loader ||
        oldWidget.metricLoader != widget.metricLoader ||
        oldWidget.recommendationLoader != widget.recommendationLoader) {
      _future = _load();
    }
  }

  Future<_GoalData> _load() async {
    final bindings = widget.loader == null ? AppBindings.production() : null;
    final bodyProfile = await (widget.loader?.call() ?? bindings!.bodyProfileRepository.get());

    BodyMetric? latestMetric;
    try {
      if (widget.metricLoader != null) {
        latestMetric = await widget.metricLoader!.call();
      } else if (widget.loader == null) {
        final items = await bindings!.bodyMetricsRepository.list();
        latestMetric = AdaptiveGoalService.pickLatestMetric(items);
      }
    } catch (_) {
      latestMetric = null;
    }

    ProfileDraft? canonical;
    if (widget.loader == null) {
      try {
        final cached = await bindings!.personalizationRepository.getProfileCached();
        canonical = cached.data;
      } catch (_) {
        canonical = null;
      }
    }

    final effective = AdaptiveGoalService.resolveEffective(
      bodyProfile: bodyProfile,
      latestMetric: latestMetric,
      canonicalProfile: canonical,
    );

    final l10n = _l10n();
    final AdaptiveGoalRecommendation recommendation;
    if (widget.recommendationLoader != null) {
      recommendation = await widget.recommendationLoader!.call(
        effective.profile,
        effective.latestMetric,
      );
    } else {
      recommendation = await AdaptiveGoalService.recommendWithIntelligence(
        profile: effective.profile,
        latestMetric: effective.latestMetric,
        intelligenceRepository:
            widget.loader == null ? bindings!.healthIntelligenceRepository : null,
        l10n: l10n,
      );
    }
    return _GoalData(
      profile: effective.profile,
      latestMetric: effective.latestMetric,
      recommendation: recommendation,
      missingEssential: effective.missingEssential,
    );
  }

  AppLocalizations _l10n() {
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    return AppLocalizations(locale);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<_GoalData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Card(
            child: ListTile(
              leading: const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              title: Text(l10n.adaptiveGoalTitle),
              subtitle: Text(l10n.adaptiveGoalSubtitle),
            ),
          );
        }
        final data = snapshot.data;
        final recommendation = data?.recommendation;
        final missingEssential = data?.missingEssential ?? const <String>[];
        if (recommendation == null || !recommendation.hasGoal || missingEssential.isNotEmpty) {
          return _buildAssessmentPrompt(context, l10n, recommendation, missingEssential);
        }
        return _buildRecommendationCard(context, l10n, recommendation, missingEssential);
      },
    );
  }

  Widget _buildAssessmentPrompt(
    BuildContext context,
    AppLocalizations l10n,
    AdaptiveGoalRecommendation? recommendation,
    List<String> missingEssential,
  ) {
    final measurements = recommendation?.measurements ?? const <String, String>{};
    final needsEssentials = missingEssential.isNotEmpty;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.auto_awesome_outlined),
              title: Text(l10n.adaptiveGoalTitle),
              subtitle: Text(l10n.adaptiveGoalSubtitle),
            ),
            if (measurements.isNotEmpty) ...[
              Text(l10n.adaptiveGoalBodyMeasurements,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              const SizedBox(height: 6),
              _MeasurementsWrap(measurements: measurements),
              const SizedBox(height: 8),
            ],
            if (needsEssentials) ...[
              Text(l10n.adaptiveGoalMissingData),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => AppRouter.open(context, RouteNames.bodyAssessment),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.adaptiveGoalCompleteProfile),
              ),
            ] else ...[
              // Have essentials but no recommendation yet — show gentle nudge, not a block.
              Text(l10n.adaptiveGoalSubtitle),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => AppRouter.open(context, RouteNames.bodyAssessment),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: Text(l10n.adaptiveGoalOpenPlan),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(
    BuildContext context,
    AppLocalizations l10n,
    AdaptiveGoalRecommendation recommendation,
    List<String> missingEssential,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final goal = recommendation.goal!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_outlined, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.adaptiveGoalTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
                _EngineBadge(isMl: recommendation.isMlDriven, l10n: l10n),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              recommendation.isMlDriven ? l10n.adaptiveGoalEngineMl : l10n.adaptiveGoalEngineRules,
              style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Text(l10n.adaptiveGoalBodyMeasurements,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 6),
            _MeasurementsWrap(measurements: recommendation.measurements),
            if (recommendation.routine != null) ...[
              const SizedBox(height: 12),
              _RoutineBlock(routine: recommendation.routine!, l10n: l10n),
            ],
            if (recommendation.healthRisks.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.adaptiveGoalHealthRisksTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: recommendation.healthRisks
                    .map((r) => Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(l10n.adaptiveGoalRiskLabel(r.key), style: const TextStyle(fontSize: 11)),
                          backgroundColor: r.level == 'high' ? scheme.errorContainer : scheme.secondaryContainer,
                          side: BorderSide.none,
                        ))
                    .toList(),
              ),
            ],
            if (recommendation.actionSteps.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.adaptiveGoalActionStepsTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              const SizedBox(height: 6),
              ...recommendation.actionSteps.map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(fontSize: 12)),
                        Expanded(child: Text(l10n.adaptiveGoalStepLabel(s.key, params: s.params), style: const TextStyle(fontSize: 12))),
                      ],
                    ),
                  )),
            ],
            const SizedBox(height: 12),
            Text(l10n.adaptiveGoalChooseGoal,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            ...['gain_weight', 'gain_muscle', 'lose_weight'].map((g) => _GoalOptionTile(
                  goal: g,
                  recommended: g == goal,
                  confidence: recommendation.confidence,
                  l10n: l10n,
                  onTap: () => AppRouter.open(context, _goalRoute(g)),
                )),
            if (recommendation.reasons.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '${l10n.adaptiveGoalConfidence}: ${recommendation.confidencePercentage}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              for (final reason in recommendation.reasons)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('• $reason', style: const TextStyle(fontSize: 12)),
                ),
            ],
            if (missingEssential.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                l10n.adaptiveGoalMissingFields(missingEssential.length),
                style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () => AppRouter.open(context, _goalRoute(goal)),
              child: Text(l10n.adaptiveGoalOpenPlan),
            ),
            if (missingEssential.isNotEmpty) ...[
              const SizedBox(height: 4),
              OutlinedButton.icon(
                onPressed: () => AppRouter.open(context, RouteNames.bodyAssessment),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.adaptiveGoalCompleteProfile),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _goalRoute(String goal) => switch (goal) {
        'gain_weight' => RouteNames.gainWeight,
        'gain_muscle' => RouteNames.gainMuscle,
        _ => RouteNames.loseWeight,
      };
}

class _GoalData {
  const _GoalData({required this.profile, required this.latestMetric, required this.recommendation, required this.missingEssential});
  final BodyProfile? profile;
  final BodyMetric? latestMetric;
  final AdaptiveGoalRecommendation? recommendation;
  final List<String> missingEssential;
}

class _MeasurementsWrap extends StatelessWidget {
  const _MeasurementsWrap({required this.measurements});
  final Map<String, String> measurements;

  @override
  Widget build(BuildContext context) {
    if (measurements.isEmpty) {
      final l10n = AppLocalizations.of(context);
      return Text(l10n.adaptiveGoalNoMeasurement,
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant));
    }
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: measurements.entries
          .map((e) => Chip(
                label: Text('${e.key}: ${e.value}', style: const TextStyle(fontSize: 11)),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.zero,
              ))
          .toList(),
    );
  }
}

class _EngineBadge extends StatelessWidget {
  const _EngineBadge({required this.isMl, required this.l10n});
  final bool isMl;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isMl ? scheme.primaryContainer : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isMl ? 'ML/DL' : 'BMI',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: isMl ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _GoalOptionTile extends StatelessWidget {
  const _GoalOptionTile({
    required this.goal,
    required this.recommended,
    required this.confidence,
    required this.l10n,
    required this.onTap,
  });
  final String goal;
  final bool recommended;
  final double confidence;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = switch (goal) {
      'gain_weight' => l10n.goalPlanGainWeight,
      'gain_muscle' => l10n.goalPlanGainMuscle,
      _ => l10n.goalPlanLoseWeight,
    };
    final icon = switch (goal) {
      'gain_weight' => Icons.trending_up,
      'gain_muscle' => Icons.fitness_center,
      _ => Icons.trending_down,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: recommended ? scheme.primaryContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icon, size: 20, color: recommended ? scheme.onPrimaryContainer : scheme.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: recommended ? FontWeight.w700 : FontWeight.w500,
                      color: recommended ? scheme.onPrimaryContainer : null,
                    ),
                  ),
                ),
                if (recommended)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${(confidence * 100).round()}%',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: scheme.onPrimary),
                    ),
                  )
                else
                  const Icon(Icons.chevron_right, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoutineBlock extends StatelessWidget {
  const _RoutineBlock({required this.routine, required this.l10n});

  final AdaptiveGoalRoutine routine;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget chip(IconData icon, String text) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: scheme.primary),
              const SizedBox(width: 6),
              Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.adaptiveGoalRoutineTitle,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip(Icons.today_outlined, l10n.adaptiveGoalRoutinePerDay(routine.sessionsPerDay)),
            chip(Icons.date_range_outlined, l10n.adaptiveGoalRoutinePerWeek(routine.sessionsPerWeek)),
            chip(Icons.timer_outlined, l10n.adaptiveGoalRoutineMinutes(routine.minutesPerSession)),
            chip(Icons.bedtime_outlined, l10n.adaptiveGoalRoutineRest(routine.restDaysPerWeek)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${l10n.adaptiveGoalRoutineFocus}: ${l10n.adaptiveGoalRoutineFocusLabel(routine.focus)}',
          style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}