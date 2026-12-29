import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../common/widgets/adaptive_goal_entry_card.dart';
import '../../../features/body_metrics/models/body_metric_models.dart';
import '../../../localization/app_localizations.dart';
import '../../../router/app_router.dart';
import '../../../router/route_names.dart';
import '../controllers/body_assessment_controller.dart';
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
  BodyAssessmentController? _controller;
  Future<BodyAssessmentData>? _future;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final bindings = AppBindingsScope.maybeOf(context);
    final locale = AppLocalizations.of(context).locale;
    _controller = BodyAssessmentController(
      loader: widget.loader,
      bodyProfileRepository: bindings?.bodyProfileRepository,
      bodyMetricsRepository: bindings?.bodyMetricsRepository,
      healthIntelligenceRepository: bindings?.healthIntelligenceRepository,
      personalizationRepository: bindings?.personalizationRepository,
      localeProvider: () => locale,
    );
    _future = _load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _openAndReload(String route) async {
    await AppRouter.open(context, route);
    if (!mounted) return;
    _reload();
  }

  Future<BodyAssessmentData> _load() async {
    final override = widget.loader;
    if (override != null) {
      final recommendation = await override();
      return BodyAssessmentData(
        effective: EffectiveBodyData(
          profile: const BodyProfile(heightCm: 170, weightKg: 70),
          latestMetric: null,
          missingEssential: recommendation.missingFields,
        ),
        recommendation: recommendation,
      );
    }
    return _controller!.loadAssessment();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final body = FutureBuilder<BodyAssessmentData>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data;
        final recommendation =
            data?.recommendation ??
            AdaptiveGoalService.recommend(const BodyProfile(), l10n: l10n);
        final effective =
            data?.effective ??
            EffectiveBodyData(
              profile: const BodyProfile(),
              latestMetric: null,
              missingEssential: recommendation.missingFields,
            );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            AdaptiveGoalEntryCard(
              loader: () async => effective.profile,
              metricLoader: () async => effective.latestMetric,
              recommendationLoader: (_, _) async => recommendation,
            ),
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
}
