import 'dart:ui' show Locale;

import '../../../bindings/app_bindings.dart';
import '../../../data/models/async_controller.dart';
import '../../../data/repositories/body_metrics_repository.dart';
import '../../../data/repositories/body_profile_repository.dart';
import '../../../data/repositories/health_intelligence_repository.dart';
import '../../../data/repositories/personalization_repository.dart';
import '../../../localization/app_localizations.dart';
import '../../body_metrics/models/body_metric_models.dart';
import '../../personalization/models/profile_models.dart';
import '../models/adaptive_goal_models.dart';
import '../services/adaptive_goal_service.dart';

/// Combined result loaded for adaptive body assessment and goal recommendation.
class BodyAssessmentData {
  const BodyAssessmentData({
    required this.effective,
    required this.recommendation,
  });

  final EffectiveBodyData effective;
  final AdaptiveGoalRecommendation recommendation;
}

/// Loads body profile, latest body metric, and canonical profile, merges them
/// via [AdaptiveGoalService.resolveEffective], and computes the hybrid ML/rules
/// recommendation.
class BodyAssessmentController extends AsyncController<AdaptiveGoalRecommendation> {
  BodyAssessmentController({
    AsyncLoader<AdaptiveGoalRecommendation>? loader,
    this.bodyProfileRepository,
    this.bodyMetricsRepository,
    this.healthIntelligenceRepository,
    this.personalizationRepository,
    this.localeProvider,
  }) : super(
         loader ??
             () => _loadRecommendation(
               bodyProfileRepository: bodyProfileRepository,
               bodyMetricsRepository: bodyMetricsRepository,
               healthIntelligenceRepository: healthIntelligenceRepository,
               personalizationRepository: personalizationRepository,
               localeProvider: localeProvider,
             ),
       );

  final BodyProfileRepository? bodyProfileRepository;
  final BodyMetricsRepository? bodyMetricsRepository;
  final HealthIntelligenceRepository? healthIntelligenceRepository;
  final PersonalizationRepository? personalizationRepository;
  final Locale Function()? localeProvider;

  BodyAssessmentData? _lastData;

  /// Latest merged profile data and recommendation, when loaded through the
  /// repositories.
  BodyAssessmentData? get lastData => _lastData;

  Future<BodyAssessmentData> loadAssessment({
    BodyProfile? profileOverride,
    BodyMetric? metricOverride,
    bool useCanonicalProfile = true,
    Future<AdaptiveGoalRecommendation> Function(
      BodyProfile profile,
      BodyMetric? metric,
    )?
    recommendationOverride,
  }) async {
    final l10n = AppLocalizations(localeProvider?.call() ?? const Locale('en'));
    BodyProfile? bodyProfile = profileOverride;
    BodyMetric? latestMetric = metricOverride;
    ProfileDraft? canonical;

    if (profileOverride == null) {
      final bindings = bodyProfileRepository == null
          ? AppBindings.production()
          : null;
      final repo = bodyProfileRepository ?? bindings!.bodyProfileRepository;
      try {
        bodyProfile = await repo.get();
      } catch (_) {
        bodyProfile = null;
      }
    }

    if (metricOverride == null && profileOverride == null) {
      final bindings = bodyMetricsRepository == null
          ? AppBindings.production()
          : null;
      final repo = bodyMetricsRepository ?? bindings!.bodyMetricsRepository;
      try {
        latestMetric = AdaptiveGoalService.pickLatestMetric(await repo.list());
      } catch (_) {
        latestMetric = null;
      }
    }

    if (useCanonicalProfile) {
      final bindings = personalizationRepository == null
          ? AppBindings.production()
          : null;
      final repo =
          personalizationRepository ?? bindings!.personalizationRepository;
      try {
        canonical = (await repo.getProfileCached()).data;
      } catch (_) {
        canonical = null;
      }
    }

    final effective = AdaptiveGoalService.resolveEffective(
      bodyProfile: bodyProfile,
      latestMetric: latestMetric,
      canonicalProfile: canonical,
    );

    final AdaptiveGoalRecommendation recommendation;
    if (recommendationOverride != null) {
      recommendation = await recommendationOverride(
        effective.profile,
        effective.latestMetric,
      );
    } else {
      final bindings =
          (healthIntelligenceRepository == null && profileOverride == null)
          ? AppBindings.production()
          : null;
      recommendation = await AdaptiveGoalService.recommendWithIntelligence(
        profile: effective.profile,
        latestMetric: effective.latestMetric,
        intelligenceRepository:
            healthIntelligenceRepository ??
            bindings?.healthIntelligenceRepository,
        l10n: l10n,
      );
    }

    final data = BodyAssessmentData(
      effective: effective,
      recommendation: recommendation,
    );
    _lastData = data;
    return data;
  }

  static Future<AdaptiveGoalRecommendation> _loadRecommendation({
    BodyProfileRepository? bodyProfileRepository,
    BodyMetricsRepository? bodyMetricsRepository,
    HealthIntelligenceRepository? healthIntelligenceRepository,
    PersonalizationRepository? personalizationRepository,
    Locale Function()? localeProvider,
  }) async {
    final helper = BodyAssessmentController(
      loader: () async => const AdaptiveGoalRecommendation(
        goal: null,
        confidence: 0,
        reasons: [],
        sources: [],
        missingFields: [],
      ),
      bodyProfileRepository: bodyProfileRepository,
      bodyMetricsRepository: bodyMetricsRepository,
      healthIntelligenceRepository: healthIntelligenceRepository,
      personalizationRepository: personalizationRepository,
      localeProvider: localeProvider,
    );
    final data = await helper.loadAssessment();
    helper.dispose();
    return data.recommendation;
  }
}
