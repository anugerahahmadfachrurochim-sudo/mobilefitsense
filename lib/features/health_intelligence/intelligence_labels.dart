import '../../../data/models/intelligence_result.dart';
import '../../../localization/app_localizations.dart';

/// Maps stable backend ids to localized labels. Unknown ids fall back to a
/// generic localized label instead of leaking raw backend prose.
String intelligenceStatusLabel(AppLocalizations l10n, String status) {
  return switch (status) {
    'ok' => l10n.intelligenceStatusOk,
    'insufficient_data' => l10n.intelligenceStatusInsufficient,
    'stale' => l10n.intelligenceStatusStale,
    'invalid' => l10n.intelligenceStatusInvalid,
    _ => l10n.intelligenceStatusError,
  };
}

String intelligenceQualityLabel(AppLocalizations l10n, String quality) {
  return switch (quality) {
    'high' => l10n.qualityHigh,
    'medium' => l10n.qualityMedium,
    'low' => l10n.qualityLow,
    _ => l10n.qualityInsufficient,
  };
}

String intelligenceSourceLabel(AppLocalizations l10n, String source) {
  return switch (source) {
    'manual' => l10n.sourceManual,
    'sensor' => l10n.sourceSensor,
    'wearable' => l10n.sourceWearable,
    'gps' => l10n.sourceGps,
    'activity_sync' => l10n.sourceActivitySync,
    'glucometer' => l10n.sourceGlucometer,
    'ecg' => l10n.sourceEcg,
    'lab' => l10n.sourceLab,
    'integration' => l10n.sourceIntegration,
    'body_metrics' => l10n.sourceBodyMetrics,
    'activity' => l10n.sourceActivity,
    _ => l10n.intelligenceSource,
  };
}

String intelligenceLimitationLabel(AppLocalizations l10n, String key) {
  return switch (key) {
    'limitation_screening_not_diagnosis' => l10n.limitationNotDiagnosis,
    'limitation_organ_systems_inferred' ||
    'limitation_organ_inferred' => l10n.limitationOrganInferred,
    'limitation_user_supplied_data' => l10n.limitationUserData,
    'limitation_ml_not_validated_medical' => l10n.limitationMlNotValidated,
    'limitation_stale_data' => l10n.intelligenceStaleData,
    'fitness_signal_not_medical_diagnosis' => l10n.limitationNotDiagnosis,
    'activity_requires_supported_activity_kind' => l10n.limitationActivityKind,
    _ => l10n.limitationOther,
  };
}

String intelligenceSafetyLabel(AppLocalizations l10n, String key) {
  return switch (key) {
    'safety_emergency_red_flag' => l10n.safetyEmergency,
    'safety_urgent_consultation' => l10n.safetyUrgentConsult,
    'safety_mental_health_support' => l10n.safetyMentalHealth,
    _ => l10n.intelligenceLimitations,
  };
}

/// Human-readable confidence as a percentage, clamped to the contract range.
String intelligenceConfidenceLabel(IntelligenceResult result) {
  return '${(result.confidence * 100).round()}%';
}
