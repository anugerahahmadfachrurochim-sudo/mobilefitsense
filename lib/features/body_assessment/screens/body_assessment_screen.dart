import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../features/body_metrics/models/body_metric_models.dart';
import '../../../features/personalization/models/profile_models.dart';
import '../../../localization/app_localizations.dart';
import '../../../router/app_router.dart';
import '../../../router/route_names.dart';
import '../models/adaptive_goal_models.dart';
import '../services/adaptive_goal_service.dart';

class BodyAssessmentScreen extends StatefulWidget {
  const BodyAssessmentScreen({super.key, this.loader, this.embedded = false});

  final Future<AdaptiveGoalRecommendation> Function()? loader;

  /// When true, renders only the body (for use inside an existing tab scaffold).
  final bool embedded;

  @override
  State<BodyAssessmentScreen> createState() => _BodyAssessmentScreenState();
}

class _BodyAssessmentScreenState extends State<BodyAssessmentScreen> {
  Future<AdaptiveGoalRecommendation>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= widget.loader?.call() ?? _load();
  }

  void _reload() {
    setState(() {
      _future = widget.loader?.call() ?? _load();
    });
  }

  Future<void> _openAndReload(String route) async {
    await AppRouter.open(context, route);
    if (!mounted) return;
    _reload();
  }

  Future<AdaptiveGoalRecommendation> _load() async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    final profileRepo =
        bindings?.bodyProfileRepository ?? AppBindings.production().bodyProfileRepository;
    final metricsRepo =
        bindings?.bodyMetricsRepository ?? AppBindings.production().bodyMetricsRepository;
    final intelligenceRepo =
        bindings?.healthIntelligenceRepository ??
        AppBindings.production().healthIntelligenceRepository;
    final personalizationRepo =
        bindings?.personalizationRepository ??
        AppBindings.production().personalizationRepository;

    BodyProfile? bodyProfile;
    try {
      bodyProfile = await profileRepo.get();
    } catch (_) {}
    BodyMetric? latestMetric;
    try {
      final metrics = await metricsRepo.list();
      latestMetric = AdaptiveGoalService.pickLatestMetric(metrics);
    } catch (_) {
      // Latest metric is optional; recommendation can still run.
    }
    ProfileDraft? canonical;
    try {
      final cached = await personalizationRepo.getProfileCached();
      canonical = cached.data;
    } catch (_) {}

    final effective = AdaptiveGoalService.resolveEffective(
      bodyProfile: bodyProfile,
      latestMetric: latestMetric,
      canonicalProfile: canonical,
    );

    return AdaptiveGoalService.recommendWithIntelligence(
      profile: effective.profile,
      latestMetric: effective.latestMetric,
      intelligenceRepository: intelligenceRepo,
      l10n: l10n,
    );
  }
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final body = FutureBuilder<AdaptiveGoalRecommendation>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final recommendation =
            snapshot.data ??
            AdaptiveGoalService.recommend(
              const BodyProfile(),
              l10n: l10n,
            );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(
              l10n.adaptiveGoalSubtitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              recommendation.isMlDriven
                  ? l10n.adaptiveGoalPersonalized
                  : l10n.adaptiveGoalBasic,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recommendation.goal == null
                          ? l10n.adaptiveGoalMissingData
                          : _goalLabel(l10n, recommendation.goal!),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    if (recommendation.goal != null)
                      Text(
                        '${l10n.adaptiveGoalConfidence}: '
                        '${(recommendation.confidence * 100).round()}%',
                      ),
                    for (final reason in recommendation.reasons) ...[
                      const SizedBox(height: 8),
                      Text('• $reason'),
                    ],
                  ],
                ),
              ),
            ),
            if (recommendation.measurements.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.bodyDataUsedAi,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      for (final entry in recommendation.measurements.entries)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('${entry.key}: ${entry.value}'),
                        ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (recommendation.missingFields.isNotEmpty)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l10n.adaptiveGoalCompleteProfile),
                  subtitle: Text(
                    l10n.adaptiveGoalMissingFields(
                      recommendation.missingFields.length,
                    ),
                  ),
                  onTap: () => _openAndReload(RouteNames.bodyMetrics),
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _openAndReload(RouteNames.bodyMetrics),
              icon: const Icon(Icons.straighten_outlined),
              label: Text(l10n.adaptiveGoalUpdateMeasurements),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () =>
                  AppRouter.open(context, RouteNames.healthDataSettings),
              icon: const Icon(Icons.watch_outlined),
              label: Text(l10n.adaptiveGoalConnectWearable),
            ),
            if (recommendation.goal != null) ...[
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => AppRouter.open(context, RouteNames.recommendedGoal),
                child: Text(l10n.adaptiveGoalOpenPlan),
              ),
            ],
          ],
        );
      },
    );

    if (widget.embedded) return body;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.adaptiveGoalTitle)),
      body: body,
    );
  }

  String _goalLabel(AppLocalizations l10n, String goal) => switch (goal) {
    'gain_weight' => l10n.goalPlanGainWeight,
    'gain_muscle' => l10n.goalPlanGainMuscle,
    _ => l10n.goalPlanLoseWeight,
  };
}
