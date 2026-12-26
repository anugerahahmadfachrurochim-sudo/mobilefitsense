import '../../../data/models/intelligence_result.dart';

class HeartRateZone {
  const HeartRateZone({
    required this.name,
    required this.minBpm,
    required this.maxBpm,
    required this.purpose,
  });

  final String name;
  final int minBpm;
  final int maxBpm;
  final String purpose;

  factory HeartRateZone.fromJson(Map<String, dynamic> json) {
    return HeartRateZone(
      name: json['name'] as String? ?? '',
      minBpm: (json['minBpm'] as num?)?.toInt() ?? 0,
      maxBpm: (json['maxBpm'] as num?)?.toInt() ?? 0,
      purpose: json['purpose'] as String? ?? '',
    );
  }
}

class HeartRateSummary {
  const HeartRateSummary({
    this.latestBpm,
    this.restingBpm,
    this.status = 'unknown',
    this.maxBpm = 0,
    this.zones = const [],
  });

  final int? latestBpm;
  final int? restingBpm;
  final String status;
  final int maxBpm;
  final List<HeartRateZone> zones;

  factory HeartRateSummary.fromJson(Object? json) {
    final source = json is Map<String, dynamic>
        ? json
        : const <String, dynamic>{};
    final zones = source['zones'];
    return HeartRateSummary(
      latestBpm: (source['latestBpm'] as num?)?.toInt(),
      restingBpm: (source['restingBpm'] as num?)?.toInt(),
      status: source['status'] as String? ?? 'unknown',
      maxBpm: (source['maxBpm'] as num?)?.toInt() ?? 0,
      zones: zones is List
          ? zones
                .whereType<Map<String, dynamic>>()
                .map(HeartRateZone.fromJson)
                .toList(growable: false)
          : const [],
    );
  }
}

class VitalBand {
  const VitalBand({
    this.value,
    this.secondary,
    this.category = 'unknown',
    this.label = '',
  });

  final int? value;
  final int? secondary;
  final String category;
  final String label;

  factory VitalBand.fromJson(
    Object? json, {
    String valueKey = 'systolic',
    String? secondaryKey,
  }) {
    final source = json is Map<String, dynamic>
        ? json
        : const <String, dynamic>{};
    return VitalBand(
      value: (source[valueKey] as num?)?.toInt(),
      secondary: secondaryKey == null
          ? null
          : (source[secondaryKey] as num?)?.toInt(),
      category:
          source['category'] as String? ??
          source['status'] as String? ??
          'unknown',
      label: source['label'] as String? ?? '',
    );
  }
}

class RiskScore {
  const RiskScore({
    required this.kind,
    required this.score,
    required this.level,
    this.factors = const [],
  });

  final String kind;
  final int score;
  final String level;
  final List<String> factors;

  factory RiskScore.fromJson(Map<String, dynamic> json) {
    final factors = json['factors'];
    return RiskScore(
      kind: json['kind'] as String? ?? '',
      score: (json['score'] as num?)?.toInt() ?? 0,
      level: json['level'] as String? ?? 'low',
      factors: factors is List
          ? factors.whereType<String>().toList(growable: false)
          : const [],
    );
  }
}

class OrganSystemStatus {
  const OrganSystemStatus({
    required this.system,
    required this.organ,
    required this.status,
    this.signals = const [],
    this.advice = '',
  });

  final String system;
  final String organ;
  final String status;
  final List<String> signals;
  final String advice;

  factory OrganSystemStatus.fromJson(Map<String, dynamic> json) {
    return OrganSystemStatus(
      system: json['system'] as String? ?? '',
      organ: json['organ'] as String? ?? '',
      status: json['status'] as String? ?? 'good',
      signals: _strings(json['signals']),
      advice: json['advice'] as String? ?? '',
    );
  }
}

class CaloriePlan {
  const CaloriePlan({
    this.goal,
    this.goalLabel,
    this.maintenanceCalories,
    this.targetCalories,
    this.dailyAdjustmentCalories,
    this.deficitCalories,
    this.estimatedWeeklyChangeKg,
    this.proteinTargetG,
    this.waterTargetMl,
    this.assumptions = const [],
    this.note,
  });
  final String? goal;
  final String? goalLabel;
  final int? maintenanceCalories;
  final int? targetCalories;
  final int? dailyAdjustmentCalories;
  final int? deficitCalories;
  final double? estimatedWeeklyChangeKg;
  final int? proteinTargetG;
  final int? waterTargetMl;
  final List<String> assumptions;
  final String? note;
  factory CaloriePlan.fromJson(Map<String, dynamic> json) => CaloriePlan(
        goal: json['goal'] as String?,
        goalLabel: json['goalLabel'] as String?,
        maintenanceCalories: (json['maintenanceCalories'] as num?)?.toInt(),
        targetCalories: (json['targetCalories'] as num?)?.toInt(),
        dailyAdjustmentCalories:
            (json['dailyAdjustmentCalories'] as num?)?.toInt(),
        deficitCalories: (json['deficitCalories'] as num?)?.toInt(),
        estimatedWeeklyChangeKg:
            (json['estimatedWeeklyChangeKg'] as num?)?.toDouble(),
        proteinTargetG: (json['proteinTargetG'] as num?)?.toInt(),
        waterTargetMl: (json['waterTargetMl'] as num?)?.toInt(),
        assumptions: (json['assumptions'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList(growable: false),
        note: json['note'] as String?,
      );
}

class WeightLossStep {
  const WeightLossStep({this.phase, this.phaseLabel, this.title, this.detail});
  final String? phase;
  final String? phaseLabel;
  final String? title;
  final String? detail;
  factory WeightLossStep.fromJson(Map<String, dynamic> json) => WeightLossStep(
        phase: json['phase'] as String?,
        phaseLabel: json['phaseLabel'] as String?,
        title: json['title'] as String?,
        detail: json['detail'] as String?,
      );
}

class WeightLossMilestone {
  const WeightLossMilestone({
    this.percent,
    this.label,
    this.weightKg,
    this.deltaKg,
    this.weeksLabel,
  });
  final int? percent;
  final String? label;
  final double? weightKg;
  final double? deltaKg;
  final String? weeksLabel;
  factory WeightLossMilestone.fromJson(Map<String, dynamic> json) =>
      WeightLossMilestone(
        percent: (json['percent'] as num?)?.toInt(),
        label: json['label'] as String?,
        weightKg: (json['weightKg'] as num?)?.toDouble(),
        deltaKg: (json['deltaKg'] as num?)?.toDouble(),
        weeksLabel: json['weeksLabel'] as String?,
      );
}

class WeightLossPlan {
  const WeightLossPlan({
    this.goal,
    this.goalLabel,
    this.currentWeightKg,
    this.targetMinKg,
    this.targetMaxKg,
    this.excessWeightKg,
    this.benefitNote,
    this.milestones = const [],
    this.steps = const [],
    this.safetyNotes = const [],
  });
  final String? goal;
  final String? goalLabel;
  final double? currentWeightKg;
  final double? targetMinKg;
  final double? targetMaxKg;
  final double? excessWeightKg;
  final String? benefitNote;
  final List<WeightLossMilestone> milestones;
  final List<WeightLossStep> steps;
  final List<String> safetyNotes;
  factory WeightLossPlan.fromJson(Map<String, dynamic> json) {
    final target = json['targetWeightKg'] is Map<String, dynamic>
        ? json['targetWeightKg'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return WeightLossPlan(
      goal: json['goal'] as String?,
      goalLabel: json['goalLabel'] as String?,
      currentWeightKg: (json['currentWeightKg'] as num?)?.toDouble(),
      targetMinKg: (target['min'] as num?)?.toDouble(),
      targetMaxKg: (target['max'] as num?)?.toDouble(),
      excessWeightKg: (json['excessWeightKg'] as num?)?.toDouble(),
      benefitNote: json['benefitNote'] as String?,
      milestones: (json['milestones'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(WeightLossMilestone.fromJson)
          .toList(growable: false),
      steps: (json['steps'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(WeightLossStep.fromJson)
          .toList(growable: false),
      safetyNotes: (json['safetyNotes'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
    );
  }
}

class HealthAssessment {
  const HealthAssessment({
    this.bmi,
    required this.bmiCategory,
    this.idealMinKg,
    this.idealMaxKg,
    required this.heartRate,
    required this.bloodPressure,
    required this.bloodGlucose,
    required this.oxygenSaturation,
    required this.bodyTemperature,
    this.risks = const [],
    this.systems = const [],
    this.recommendations = const [],
    this.modelVersion = '',
    this.disclaimer = '',
    this.obesityClass,
    this.obesityClassLabel,
    this.healthRiskLevel,
    this.healthRiskLabel,
    this.riskIndicators = const [],
    this.riskIndicatorsNote,
    this.caloriePlan,
    this.weightLossPlan,
    this.personalized = false,
  });

  final double? bmi;
  final String bmiCategory;
  final double? idealMinKg;
  final double? idealMaxKg;
  final HeartRateSummary heartRate;
  final VitalBand bloodPressure;
  final VitalBand bloodGlucose;
  final VitalBand oxygenSaturation;
  final VitalBand bodyTemperature;
  final List<RiskScore> risks;
  final List<OrganSystemStatus> systems;
  final List<String> recommendations;
  final String modelVersion;
  final String disclaimer;
  final String? obesityClass;
  final String? obesityClassLabel;
  final String? healthRiskLevel;
  final String? healthRiskLabel;
  final List<RiskScore> riskIndicators;
  final String? riskIndicatorsNote;
  final CaloriePlan? caloriePlan;
  final WeightLossPlan? weightLossPlan;
  final bool personalized;

  factory HealthAssessment.fromJson(Map<String, dynamic> json) {
    // The ML service reports {idealWeightKg: {min, max}}; the legacy backend
    // used {idealWeight: {minKg, maxKg}}. Accept both.
    final ideal = json['idealWeightKg'] ?? json['idealWeight'];
    final idealMap = ideal is Map<String, dynamic>
        ? ideal
        : const <String, dynamic>{};
    final flags = json['vitalFlags'] is Map<String, dynamic>
        ? json['vitalFlags'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final bmiRaw = json['bmi'];
    final bmi = bmiRaw is num ? bmiRaw.toDouble() : null;
    return HealthAssessment(
      bmi: bmi,
      bmiCategory: json['bmiCategory'] as String? ?? 'unknown',
      idealMinKg: (idealMap['minKg'] ?? idealMap['min']) is num
          ? ((idealMap['minKg'] ?? idealMap['min']) as num).toDouble()
          : null,
      idealMaxKg: (idealMap['maxKg'] ?? idealMap['max']) is num
          ? ((idealMap['maxKg'] ?? idealMap['max']) as num).toDouble()
          : null,
      heartRate: json['heartRate'] is Map
          ? HeartRateSummary.fromJson(json['heartRate'])
          : HeartRateSummary(
              status: flags['heartRate'] == true ? 'attention' : 'unknown',
            ),
      bloodPressure: _flaggedBand(
        json['bloodPressure'],
        flags['bloodPressure'],
        valueKey: 'systolic',
        secondaryKey: 'diastolic',
      ),
      bloodGlucose: _flaggedBand(
        json['bloodGlucose'],
        flags['glucose'],
        valueKey: 'valueMgDl',
      ),
      oxygenSaturation: _flaggedBand(
        json['oxygenSaturation'],
        flags['oxygen'],
        valueKey: 'percent',
      ),
      bodyTemperature: _flaggedBand(
        json['bodyTemperature'],
        flags['temperature'],
        valueKey: 'celsius',
      ),
      risks: _objects(json['risks'], RiskScore.fromJson),
      systems: json['systems'] is List
          ? _objects(json['systems'], OrganSystemStatus.fromJson)
          : _organSystems(json['organSystems']),
      recommendations: _strings(json['recommendations']),
      modelVersion: json['modelVersion'] as String? ?? 'health-rules-v1',
      disclaimer: json['disclaimer'] as String? ?? '',
      obesityClass: json['obesityClass'] as String?,
      obesityClassLabel: json['obesityClassLabel'] as String?,
      healthRiskLevel: json['healthRiskLevel'] as String?,
      healthRiskLabel: json['healthRiskLabel'] as String?,
      riskIndicators: (json['riskIndicators'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map((e) => RiskScore.fromJson({
                'kind': e['kind'] ?? e['id'],
                'score': e['score'],
                'level': e['level'],
                'factors': e['factors'] ?? e['factor_keys'] ?? const [],
              }))
          .toList(growable: false),
      riskIndicatorsNote: json['riskIndicatorsNote'] as String?,
      caloriePlan: json['caloriePlan'] is Map<String, dynamic>
          ? CaloriePlan.fromJson(json['caloriePlan'] as Map<String, dynamic>)
          : null,
      weightLossPlan: json['weightLossPlan'] is Map<String, dynamic>
          ? WeightLossPlan.fromJson(json['weightLossPlan'] as Map<String, dynamic>)
          : null,
      personalized: json['bodyProfile'] is Map<String, dynamic>
          ? (json['bodyProfile'] as Map<String, dynamic>)['complete'] == true
          : (bmi != null),
    );
  }

  static VitalBand _flaggedBand(
    Object? source,
    Object? flag, {
    required String valueKey,
    String? secondaryKey,
  }) {
    if (source is Map<String, dynamic>) {
      return VitalBand.fromJson(
        source,
        valueKey: valueKey,
        secondaryKey: secondaryKey,
      );
    }
    return VitalBand(category: flag == true ? 'attention' : 'unknown');
  }

  static List<OrganSystemStatus> _organSystems(Object? value) {
    if (value is! Map<String, dynamic>) return const [];
    return [
      for (final entry in value.entries)
        if (entry.value is Map<String, dynamic>)
          OrganSystemStatus(
            system: entry.key,
            organ: entry.key,
            status:
                (entry.value as Map<String, dynamic>)['status'] as String? ??
                'unknown',
            signals: _strings(
              (entry.value as Map<String, dynamic>)['evidence'],
            ),
            advice:
                (entry.value as Map<String, dynamic>)['note'] as String? ?? '',
          ),
    ];
  }
}

class HealthScreeningResult {
  const HealthScreeningResult({required this.intelligence, this.assessment});

  final IntelligenceResult intelligence;
  final HealthAssessment? assessment;

  factory HealthScreeningResult.fromJson(Map<String, dynamic> json) {
    final intelligence = IntelligenceResult.fromJson(json);
    HealthAssessment? assessment;
    final health = intelligence.result['health'];
    if (health is Map<String, dynamic>) {
      assessment = HealthAssessment.fromJson(health);
    } else if (intelligence.result.isNotEmpty) {
      try {
        assessment = HealthAssessment.fromJson(intelligence.result);
      } catch (_) {
        assessment = null;
      }
    }
    return HealthScreeningResult(
      intelligence: intelligence,
      assessment: assessment,
    );
  }
}

class SymptomItem {
  const SymptomItem({
    required this.id,
    required this.label,
    required this.system,
    required this.organ,
    this.redFlag = false,
  });

  final String id;
  final String label;
  final String system;
  final String organ;
  final bool redFlag;

  factory SymptomItem.fromJson(Map<String, dynamic> json) {
    return SymptomItem(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      system: json['system'] as String? ?? '',
      organ: json['organ'] as String? ?? '',
      redFlag: json['redFlag'] as bool? ?? false,
    );
  }
}

class PossibleCondition {
  const PossibleCondition({
    required this.id,
    required this.name,
    required this.matchPercent,
    required this.severity,
    this.matchedSymptoms = const [],
    this.note = '',
  });

  final String id;
  final String name;
  final int matchPercent;
  final String severity;
  final List<String> matchedSymptoms;
  final String note;

  factory PossibleCondition.fromJson(Map<String, dynamic> json) {
    return PossibleCondition(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      matchPercent: (json['matchPercent'] as num?)?.toInt() ?? 0,
      severity: json['severity'] as String? ?? 'mild',
      matchedSymptoms: _strings(json['matchedSymptoms']),
      note: json['note'] as String? ?? '',
    );
  }
}

class BodySystemSummary {
  const BodySystemSummary({
    required this.system,
    this.organs = const [],
    this.symptoms = const [],
  });

  final String system;
  final List<String> organs;
  final List<String> symptoms;

  factory BodySystemSummary.fromJson(Map<String, dynamic> json) {
    return BodySystemSummary(
      system: json['system'] as String? ?? '',
      organs: _strings(json['organs']),
      symptoms: _strings(json['symptoms']),
    );
  }
}

class SymptomCheckResult {
  const SymptomCheckResult({
    required this.urgency,
    required this.urgencyLabel,
    this.reportId = '',
    this.conditions = const [],
    this.bodySystems = const [],
    this.redFlags = const [],
    this.recommendations = const [],
    this.modelVersion = 'symptom-rules-v1',
    this.disclaimer = '',
    this.createdAt,
  });

  final String reportId;
  final String urgency;
  final String urgencyLabel;
  final List<PossibleCondition> conditions;
  final List<BodySystemSummary> bodySystems;
  final List<String> redFlags;
  final List<String> recommendations;
  final String modelVersion;
  final String disclaimer;
  final DateTime? createdAt;

  factory SymptomCheckResult.fromJson(Map<String, dynamic> json) {
    return SymptomCheckResult(
      reportId: json['reportId'] as String? ?? '',
      urgency: json['urgency'] as String? ?? 'self_care',
      urgencyLabel: json['urgencyLabel'] as String? ?? '',
      conditions: _objects(
        json['possibleConditions'],
        PossibleCondition.fromJson,
      ),
      bodySystems: _objects(json['bodySystems'], BodySystemSummary.fromJson),
      redFlags: _strings(json['redFlags']),
      recommendations: _strings(json['recommendations']),
      modelVersion: json['modelVersion'] as String? ?? 'symptom-rules-v1',
      disclaimer: json['disclaimer'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }
}

class SymptomCheckInput {
  const SymptomCheckInput({
    required this.symptomIds,
    this.severity = 'mild',
    this.durationDays = 0,
  });

  final List<String> symptomIds;
  final String severity;
  final int durationDays;

  Map<String, dynamic> toJson() => {
    'symptomIds': symptomIds,
    'severity': severity,
    'durationDays': durationDays,
  };
}

List<String> _strings(Object? value) {
  if (value is! List) return const [];
  return value.whereType<String>().toList(growable: false);
}

List<T> _objects<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  return value
      .whereType<Map<String, dynamic>>()
      .map(parse)
      .toList(growable: false);
}
