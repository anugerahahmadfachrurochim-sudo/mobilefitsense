import 'dart:ui' show Locale;

import '../../../data/repositories/health_intelligence_repository.dart';
import '../../../localization/app_localizations.dart';
import '../../body_metrics/models/body_metric_models.dart';
import '../../personalization/models/profile_models.dart';
import '../models/adaptive_goal_models.dart';

/// Effective body data merged from body-profile, latest metric, and canonical
/// /users/me profile. Used so the UI never asks to "complete profile" when the
/// canonical profile already has the essential fields.
class EffectiveBodyData {
  const EffectiveBodyData({
    required this.profile,
    required this.latestMetric,
    required this.missingEssential,
  });
  final BodyProfile profile;
  final BodyMetric? latestMetric;
  /// Only essential fields (height, weight) missing. Empty = profile usable.
  final List<String> missingEssential;

  bool get hasEssentials => missingEssential.isEmpty;
}

/// Hybrid ML + BMI rules goal recommendation.
///
/// ML path: sends the full body profile to the backend ML /analyze endpoint
/// (the same engine used by the AI coach) and maps the predicted goal +
/// confidence to an [AdaptiveGoalRecommendation]. This uses ALL available body
/// data (height, weight, waist, body fat, muscle mass, age, sex, activity).
///
/// Fallback: deterministic on-device BMI/waist rules when the ML service is
/// unavailable, so the feature still works offline.
class AdaptiveGoalService {
  /// Merges body-profile, latest metric, and canonical /users/me profile.
  /// Per-field priority: body profile > latest metric > canonical profile.
  /// Only height + weight are treated as essential for "complete profile".
  static EffectiveBodyData resolveEffective({
    BodyProfile? bodyProfile,
    BodyMetric? latestMetric,
    ProfileDraft? canonicalProfile,
  }) {
    final profile = bodyProfile ?? const BodyProfile();
    final canonical = canonicalProfile;

    double? pos(double? v) => (v != null && v > 0) ? v : null;
    String? nonEmpty(String? v) =>
        (v != null && v.trim().isNotEmpty) ? v.trim() : null;

    final heightCm = pos(profile.heightCm) ?? pos(canonical?.heightCm);
    final profileWeight = pos(profile.weightKg) ?? pos(canonical?.weightKg);
    final waistCm = pos(latestMetric?.waistCm) ?? pos(profile.waistCm);
    final gender = nonEmpty(profile.gender) ?? nonEmpty(canonical?.gender);
    final birthDate = profile.birthDate ?? canonical?.birthDate;
    final fitnessLevel = nonEmpty(profile.fitnessLevel) ??
        _mapActivityToFitnessLevel(canonical?.activityLevel);
    final bmi = profile.bmi ??
        ((heightCm != null &&
                (pos(latestMetric?.weightKg) ?? profileWeight) != null)
            ? _calcBmi(heightCm, pos(latestMetric?.weightKg) ?? profileWeight!)
            : null);

    final merged = BodyProfile(
      gender: gender,
      birthDate: birthDate,
      heightCm: heightCm,
      weightKg: profileWeight,
      waistCm: waistCm,
      fitnessLevel: fitnessLevel,
      handDominance: profile.handDominance,
      exerciseTarget: profile.exerciseTarget,
      bmi: bmi,
    );

    final missingEssential = <String>[
      if (heightCm == null) 'heightCm',
      if ((pos(latestMetric?.weightKg) ?? profileWeight) == null) 'weightKg',
    ];

    return EffectiveBodyData(
      profile: merged,
      latestMetric: latestMetric,
      missingEssential: missingEssential,
    );
  }

  /// Pick the latest metric by measuredAt (desc). Falls back to first.
  static BodyMetric? pickLatestMetric(List<BodyMetric> items) {
    if (items.isEmpty) return null;
    BodyMetric best = items.first;
    for (final m in items) {
      final at = m.measuredAt;
      final bt = best.measuredAt;
      if (at == null) continue;
      if (bt == null || at.isAfter(bt)) best = m;
    }
    return best;
  }

  static String? _mapActivityToFitnessLevel(String? activityLevel) {
    final v = activityLevel?.trim().toLowerCase();
    if (v == null || v.isEmpty) return null;
    switch (v) {
      case 'sedentary':
      case 'low':
      case 'light':
        return 'beginner';
      case 'moderate':
      case 'active':
        return 'intermediate';
      case 'very_active':
      case 'extreme':
        return 'advanced';
      default:
        return v;
    }
  }

  static double _calcBmi(double heightCm, double weightKg) {
    final h = heightCm / 100;
    if (h <= 0) return 0;
    return weightKg / (h * h);
  }

  static double? _positive(double? v) => (v != null && v > 0) ? v : null;
  const AdaptiveGoalService._();

  static const _defaultL10n = AppLocalizations(Locale('id'));

  /// Synchronous BMI-rules recommendation (backward compatible).
  static AdaptiveGoalRecommendation recommend(
    BodyProfile profile, {
    AppLocalizations l10n = _defaultL10n,
  }) {
    return _bmiRulesRecommendation(profile, l10n, latestMetric: null);
  }

  /// Async recommendation that uses the ML/DL backend when available.
  ///
  /// Gathers ALL user body measurements (profile + latest metric) and sends
  /// them to the intelligence service so the model can decide between
  /// gain_weight / gain_muscle / lose_weight.
  static Future<AdaptiveGoalRecommendation> recommendWithIntelligence({
    required BodyProfile profile,
    BodyMetric? latestMetric,
    HealthIntelligenceRepository? intelligenceRepository,
    Future<dynamic> Function(Map<String, dynamic> payload)? analyzer,
    AppLocalizations l10n = _defaultL10n,
  }) async {
    final measurements = collectMeasurements(
      profile: profile,
      latestMetric: latestMetric,
      l10n: l10n,
    );
    final fallback = _bmiRulesRecommendation(
      profile,
      l10n,
      latestMetric: latestMetric,
      measurements: measurements,
    );

    if (intelligenceRepository == null && analyzer == null) return fallback;

    try {
      final payload = _buildAnalyzePayload(profile, latestMetric);
      final dynamic result;
      if (analyzer != null) {
        result = await analyzer(payload);
      } else {
        result = await intelligenceRepository!.analyzeObservation(
          observation: payload,
          locale: l10n.locale.languageCode,
        );
      }
      final ml = _fromIntelligenceResult(
        result: result,
        l10n: l10n,
        measurements: measurements,
        fallback: fallback,
      );
      return ml ?? fallback;
    } catch (_) {
      // ML unavailable -> deterministic BMI fallback (still uses all data).
      return fallback;
    }
  }

  /// Collects ALL known body measurements into a display map.
  static Map<String, String> collectMeasurements({
    required BodyProfile profile,
    BodyMetric? latestMetric,
    required AppLocalizations l10n,
  }) {
    final out = <String, String>{};
    void put(String label, String? value) {
      if (value != null && value.isNotEmpty) out[label] = value;
    }

    put(l10n.adaptiveGoalMeasurementHeight,
        profile.heightCm != null ? '${_fmt(profile.heightCm!)} cm' : null);
    final weight = latestMetric?.weightKg ?? profile.weightKg;
    put(l10n.adaptiveGoalMeasurementWeight,
        weight != null ? '${_fmt(weight)} kg' : null);
    final bmi = _resolveBmi(profile, latestMetric: latestMetric);
    put(l10n.adaptiveGoalMeasurementBmi,
        bmi != null ? _fmt(bmi) : null);
    final waist = latestMetric?.waistCm ?? profile.waistCm;
    put(l10n.adaptiveGoalMeasurementWaist,
        waist != null ? '${_fmt(waist)} cm' : null);
    put(l10n.adaptiveGoalMeasurementBodyFat,
        latestMetric?.bodyFatPercent != null
            ? '${_fmt(latestMetric!.bodyFatPercent!)} %'
            : null);
    put(l10n.adaptiveGoalMeasurementMuscle,
        latestMetric?.muscleMassKg != null
            ? '${_fmt(latestMetric!.muscleMassKg!)} kg'
            : null);
    final age = _ageYears(profile.birthDate);
    put(l10n.adaptiveGoalMeasurementAge, age != null ? '$age' : null);
    put(l10n.adaptiveGoalMeasurementSex, _sexLabel(profile.gender, l10n));
    return out;
  }

  static Map<String, dynamic> _buildAnalyzePayload(
    BodyProfile profile,
    BodyMetric? latestMetric,
  ) {
    final payload = <String, dynamic>{};
    void put(String k, Object? v) {
      if (v != null) payload[k] = v;
    }

    put('height_cm', profile.heightCm);
    put('body_weight_kg', latestMetric?.weightKg ?? profile.weightKg);
    put('waist_cm', latestMetric?.waistCm ?? profile.waistCm);
    put('body_fat_percent', latestMetric?.bodyFatPercent);
    put('muscle_mass_kg', latestMetric?.muscleMassKg);
    final age = _ageYears(profile.birthDate);
    put('age_years', age);
    put('sex', _sexCode(profile.gender));
    put('activity_kind', _activityKind(profile.fitnessLevel));
    // Include profile context as metadata for the service
    put('source', 'mobile_adaptive_goal');
    return payload;
  }

  static AdaptiveGoalRecommendation? _fromIntelligenceResult({
    required dynamic result,
    required AppLocalizations l10n,
    required Map<String, String> measurements,
    required AdaptiveGoalRecommendation fallback,
  }) {
    try {
      final Map<String, dynamic> models;
      final Map<String, dynamic> rawResult;
      if (result is Map) {
        final map = result.cast<String, dynamic>();
        models = (map['models'] as Map?)?.cast<String, dynamic>() ?? const {};
        rawResult = (map['result'] as Map?)?.cast<String, dynamic>() ?? const {};
      } else {
        models = (result.models as Map?)?.cast<String, dynamic>() ?? const {};
        rawResult = (result.result as Map?)?.cast<String, dynamic>() ?? const {};
      }

      Map<String, dynamic>? goal;
      // Prefer models.goalRecommendation then result.goalRecommendation
      final mg = models['goalRecommendation'];
      if (mg is Map) goal = mg.cast<String, dynamic>();
      final rg = rawResult['goalRecommendation'];
      if (goal == null && rg is Map) goal = rg.cast<String, dynamic>();
      if (goal == null) return null;

      final goalName = goal['goal'] as String?;
      if (goalName == null || goalName.isEmpty) return null;

      final confidence = (goal['confidence'] as num?)?.toDouble() ?? 0.5;
      final reasonsRaw = goal['reasons'];
      final reasonKeys = reasonsRaw is List
          ? reasonsRaw.whereType<String>().toList()
          : const <String>[];
      final reasons = reasonKeys
          .map((k) => _reasonText(k, l10n, measurements))
          .where((s) => s.isNotEmpty)
          .toList();
      final missing = (goal['missingFields'] is List)
          ? (goal['missingFields'] as List).whereType<String>().toList()
          : fallback.missingFields;
      final scoresRaw = goal['scores'];
      final scores = <String, double>{};
      if (scoresRaw is Map) {
        for (final e in scoresRaw.entries) {
          if (e.value is num) scores[e.key.toString()] = (e.value as num).toDouble();
        }
      }
      final engine = (goal['engine'] as String?) ?? 'ml_hybrid_v1';
      final used = <String, String>{...measurements};
      final mu = goal['measurementsUsed'];
      if (mu is Map) {
        if (mu['bmi'] != null && !used.containsKey(l10n.adaptiveGoalMeasurementBmi)) {
          used[l10n.adaptiveGoalMeasurementBmi] = _fmt((mu['bmi'] as num).toDouble());
        }
      }
      final routine = AdaptiveGoalRoutine.fromJson(
        goal['routine'] is Map ? (goal['routine'] as Map).cast<String, dynamic>() : null,
      );
      final healthRisks = <AdaptiveGoalRisk>[];
      final hr = goal['healthRisks'];
      if (hr is List) {
        for (final item in hr.whereType<Map>()) {
          final k = item['key'];
          final lvl = item['level'];
          if (k is String && lvl is String) healthRisks.add(AdaptiveGoalRisk(key: k, level: lvl));
        }
      }
      final actionSteps = <AdaptiveGoalActionStep>[];
      final as = goal['actionSteps'];
      if (as is List) {
        for (final item in as.whereType<Map>()) {
          final k = item['key'];
          if (k is String) actionSteps.add(AdaptiveGoalActionStep(key: k, params: (item['params'] as String?) ?? ''));
        }
      }

      return AdaptiveGoalRecommendation(
        goal: goalName,
        confidence: confidence.clamp(0.0, 1.0),
        reasons: reasons.isEmpty ? fallback.reasons : reasons,
        sources: _dedupe([...fallback.sources, 'ml_service', 'body_profile', if (latestMetricPresent(measurements)) 'body_metrics']),
        missingFields: missing,
        engine: engine,
        measurements: used,
        scores: scores,
        routine: routine ?? fallback.routine,
        healthRisks: healthRisks.isEmpty ? fallback.healthRisks : healthRisks,
        actionSteps: actionSteps.isEmpty ? fallback.actionSteps : actionSteps,
      );
    } catch (_) {
      return null;
    }
  }

  static bool latestMetricPresent(Map<String, String> m) =>
      m.keys.any((k) => k.toLowerCase().contains('lemak') || k.toLowerCase().contains('fat') || k.toLowerCase().contains('otot') || k.toLowerCase().contains('muscle'));

  static String _reasonText(String key, AppLocalizations l10n, Map<String, String> m) {
    final bmi = m[l10n.adaptiveGoalMeasurementBmi] ?? '';
    switch (key) {
      case 'bmi_underweight':
        return l10n.adaptiveGoalReasonBmiLow(bmi);
      case 'bmi_overweight':
      case 'bmi_obese':
        return l10n.adaptiveGoalReasonBmiHigh(bmi);
      case 'bmi_normal':
        return l10n.adaptiveGoalReasonBmiNormal;
      case 'body_fat_high':
        return l10n.adaptiveGoalReasonBodyFatHigh;
      case 'body_fat_low':
        return l10n.adaptiveGoalReasonBodyFatLow;
      case 'body_fat_normal':
        return l10n.adaptiveGoalReasonBodyFatNormal;
      case 'waist_to_height_high':
        return l10n.adaptiveGoalReasonWaistHigh;
      case 'muscle_ratio_low':
        return l10n.adaptiveGoalReasonMuscleLow;
      case 'balanced_recommendation':
        return l10n.adaptiveGoalReasonBalanced;
      case 'age_40_plus':
        return l10n.adaptiveGoalReasonAge40Plus;
      case 'active_strength':
        return l10n.adaptiveGoalReasonActiveStrength;
      case 'metabolic_risk_high':
        return l10n.adaptiveGoalReasonMetabolicRisk;
      case 'insufficient_body_data':
        return l10n.adaptiveGoalReasonMissingData;
      default:
        return '';
    }
  }

  static List<String> _dedupe(List<String> items) {
    final seen = <String>{};
    final out = <String>[];
    for (final i in items) {
      if (i.isEmpty) continue;
      if (seen.add(i)) out.add(i);
    }
    return out;
  }

  static AdaptiveGoalRecommendation _bmiRulesRecommendation(
    BodyProfile profile,
    AppLocalizations l10n, {
    BodyMetric? latestMetric,
    Map<String, String>? measurements,
  }) {
    final m = measurements ?? collectMeasurements(profile: profile, latestMetric: latestMetric, l10n: l10n);
    final missing = _missingFields(profile, latestMetric: latestMetric);
    final bmi = _resolveBmi(profile, latestMetric: latestMetric);

    if (bmi == null) {
      return AdaptiveGoalRecommendation(
        goal: null,
        confidence: 0,
        reasons: [l10n.adaptiveGoalReasonMissingData],
        sources: const [],
        missingFields: missing,
        engine: 'rules',
        measurements: m,
      );
    }

    final goal = bmi < 18.5
        ? 'gain_weight'
        : (bmi >= 25 ? 'lose_weight' : 'gain_muscle');
    final routine = _fallbackRoutine(goal);
    final risks = _fallbackRisks(bmi);
    final steps = _fallbackSteps(goal, routine);

    if (bmi < 18.5) {
      return AdaptiveGoalRecommendation(
        goal: goal,
        confidence: missing.isEmpty ? .88 : .72,
        reasons: [l10n.adaptiveGoalReasonBmiLow(bmi.toStringAsFixed(1))],
        sources: const ['body_profile'],
        missingFields: missing,
        engine: 'rules',
        measurements: m,
        routine: routine,
        healthRisks: risks,
        actionSteps: steps,
      );
    }

    if (bmi >= 25) {
      return AdaptiveGoalRecommendation(
        goal: goal,
        confidence: missing.isEmpty ? .90 : .75,
        reasons: [l10n.adaptiveGoalReasonBmiHigh(bmi.toStringAsFixed(1))],
        sources: const ['body_profile'],
        missingFields: missing,
        engine: 'rules',
        measurements: m,
        routine: routine,
        healthRisks: risks,
        actionSteps: steps,
      );
    }

    return AdaptiveGoalRecommendation(
      goal: goal,
      confidence: missing.isEmpty ? .84 : .68,
      reasons: [l10n.adaptiveGoalReasonBmiNormal],
      sources: const ['body_profile'],
      missingFields: missing,
      engine: 'rules',
      measurements: m,
      routine: routine,
      healthRisks: risks,
      actionSteps: steps,
    );
  }

  static List<AdaptiveGoalRisk> _fallbackRisks(double bmi) {
    final risks = <AdaptiveGoalRisk>[];
    if (bmi >= 30) {
      risks.add(const AdaptiveGoalRisk(key: 'obesity', level: 'high'));
      risks.add(const AdaptiveGoalRisk(key: 'diabetes_risk', level: 'moderate'));
      risks.add(const AdaptiveGoalRisk(key: 'hypertension_risk', level: 'moderate'));
      risks.add(const AdaptiveGoalRisk(key: 'heart_risk', level: 'moderate'));
      risks.add(const AdaptiveGoalRisk(key: 'joint_risk', level: 'moderate'));
    } else if (bmi >= 25) {
      risks.add(const AdaptiveGoalRisk(key: 'overweight', level: 'moderate'));
      risks.add(const AdaptiveGoalRisk(key: 'metabolic_risk', level: 'moderate'));
    } else if (bmi < 18.5) {
      risks.add(const AdaptiveGoalRisk(key: 'underweight', level: 'moderate'));
      risks.add(const AdaptiveGoalRisk(key: 'low_energy_risk', level: 'moderate'));
    }
    return risks;
  }

  static List<AdaptiveGoalActionStep> _fallbackSteps(String goal, AdaptiveGoalRoutine routine) {
    final base = <AdaptiveGoalActionStep>[
      AdaptiveGoalActionStep(key: 'routine_schedule', params: '${routine.sessionsPerDay}|${routine.sessionsPerWeek}|${routine.minutesPerSession}'),
    ];
    if (goal == 'lose_weight') {
      base.addAll(const [
        AdaptiveGoalActionStep(key: 'calorie_deficit'),
        AdaptiveGoalActionStep(key: 'cardio_strength_mix'),
        AdaptiveGoalActionStep(key: 'daily_steps'),
        AdaptiveGoalActionStep(key: 'low_impact_start'),
        AdaptiveGoalActionStep(key: 'sleep_hydration'),
        AdaptiveGoalActionStep(key: 'monitor_weekly'),
      ]);
    } else if (goal == 'gain_weight') {
      base.addAll(const [
        AdaptiveGoalActionStep(key: 'calorie_surplus'),
        AdaptiveGoalActionStep(key: 'strength_training'),
        AdaptiveGoalActionStep(key: 'protein_intake'),
        AdaptiveGoalActionStep(key: 'sleep_hydration'),
        AdaptiveGoalActionStep(key: 'monitor_weekly'),
      ]);
    } else {
      base.addAll(const [
        AdaptiveGoalActionStep(key: 'strength_progressive'),
        AdaptiveGoalActionStep(key: 'protein_intake'),
        AdaptiveGoalActionStep(key: 'calorie_control'),
        AdaptiveGoalActionStep(key: 'sleep_hydration'),
        AdaptiveGoalActionStep(key: 'monitor_weekly'),
      ]);
    }
    return base;
  }

  static AdaptiveGoalRoutine _fallbackRoutine(String goal) {
    switch (goal) {
      case 'gain_weight':
        return const AdaptiveGoalRoutine(
          sessionsPerDay: 1,
          sessionsPerWeek: 3,
          minutesPerSession: 35,
          restDaysPerWeek: 4,
          focus: 'strength_light',
        );
      case 'lose_weight':
        return const AdaptiveGoalRoutine(
          sessionsPerDay: 1,
          sessionsPerWeek: 5,
          minutesPerSession: 35,
          restDaysPerWeek: 2,
          focus: 'cardio_strength_mix',
        );
      case 'gain_muscle':
      default:
        return const AdaptiveGoalRoutine(
          sessionsPerDay: 1,
          sessionsPerWeek: 4,
          minutesPerSession: 45,
          restDaysPerWeek: 3,
          focus: 'strength_progressive',
        );
    }
  }

    /// Essential fields required before showing goal recommendations.
  /// Other measurements (waist/body fat/muscle/age) improve accuracy but are
  /// optional and must not block a user whose profile already has height+weight.
  static List<String> _missingFields(BodyProfile profile, {BodyMetric? latestMetric}) {
    final missing = <String>[];
    if (_positive(profile.heightCm) == null) missing.add('heightCm');
    final weight = _positive(latestMetric?.weightKg) ?? _positive(profile.weightKg);
    if (weight == null) missing.add('weightKg');
    return missing;
  }
  static double? _resolveBmi(BodyProfile profile, {BodyMetric? latestMetric}) {
    final weight = latestMetric?.weightKg ?? profile.weightKg;
    final h = profile.heightCm;
    if (h != null && weight != null && h > 0) {
      return weight / ((h / 100) * (h / 100));
    }
    return profile.bmi;
  }

  static int? _ageYears(DateTime? birthDate) {
    if (birthDate == null) return null;
    final now = DateTime.now();
    var age = now.year - birthDate.year;
    final hadBirthday = (now.month > birthDate.month) ||
        (now.month == birthDate.month && now.day >= birthDate.day);
    if (!hadBirthday) age -= 1;
    return age >= 0 && age <= 120 ? age : null;
  }

  static String? _sexCode(String? gender) {
    final g = (gender ?? '').toLowerCase();
    if (g.contains('male') && !g.contains('female')) return 'male';
    if (g.contains('female')) return 'female';
    if (g.contains('laki')) return 'male';
    if (g.contains('perem')) return 'female';
    if (g.isEmpty) return null;
    return 'other';
  }

  static String? _sexLabel(String? gender, AppLocalizations l10n) {
    final code = _sexCode(gender);
    final isEn = l10n.locale.languageCode == 'en';
    switch (code) {
      case 'male':
        return isEn ? 'Male' : 'Laki-laki';
      case 'female':
        return isEn ? 'Female' : 'Perempuan';
      case 'other':
        return isEn ? 'Other' : 'Lainnya';
      default:
        return null;
    }
  }

  static String? _activityKind(String? fitnessLevel) {
    final f = (fitnessLevel ?? '').toLowerCase();
    if (f.contains('strength') || f.contains('gym')) return 'strength';
    if (f.contains('run')) return 'running';
    if (f.contains('cycle')) return 'cycling';
    if (f.contains('swim')) return 'swimming';
    if (f.isEmpty) return null;
    return 'fitness';
  }

  static String _fmt(double v) {
    if (v == v.roundToDouble()) return v.toStringAsFixed(0);
    return v.toStringAsFixed(1);
  }
}
