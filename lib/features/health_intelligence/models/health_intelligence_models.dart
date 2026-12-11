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

class HealthAssessment {
  const HealthAssessment({
    required this.bmi,
    required this.bmiCategory,
    required this.idealMinKg,
    required this.idealMaxKg,
    required this.heartRate,
    required this.bloodPressure,
    required this.bloodGlucose,
    required this.oxygenSaturation,
    required this.bodyTemperature,
    required this.risks,
    required this.systems,
    required this.recommendations,
    this.modelVersion = 'health-rules-v1',
    this.disclaimer = '',
  });

  final double bmi;
  final String bmiCategory;
  final double idealMinKg;
  final double idealMaxKg;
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

  factory HealthAssessment.fromJson(Map<String, dynamic> json) {
    final ideal = json['idealWeight'];
    final idealMap = ideal is Map<String, dynamic>
        ? ideal
        : const <String, dynamic>{};
    return HealthAssessment(
      bmi: (json['bmi'] as num?)?.toDouble() ?? 0,
      bmiCategory: json['bmiCategory'] as String? ?? 'unknown',
      idealMinKg: (idealMap['minKg'] as num?)?.toDouble() ?? 0,
      idealMaxKg: (idealMap['maxKg'] as num?)?.toDouble() ?? 0,
      heartRate: HeartRateSummary.fromJson(json['heartRate']),
      bloodPressure: VitalBand.fromJson(
        json['bloodPressure'],
        valueKey: 'systolic',
        secondaryKey: 'diastolic',
      ),
      bloodGlucose: VitalBand.fromJson(
        json['bloodGlucose'],
        valueKey: 'valueMgDl',
      ),
      oxygenSaturation: VitalBand.fromJson(
        json['oxygenSaturation'],
        valueKey: 'percent',
      ),
      bodyTemperature: VitalBand.fromJson(
        json['bodyTemperature'],
        valueKey: 'celsius',
      ),
      risks: _objects(json['risks'], RiskScore.fromJson),
      systems: _objects(json['systems'], OrganSystemStatus.fromJson),
      recommendations: _strings(json['recommendations']),
      modelVersion: json['modelVersion'] as String? ?? 'health-rules-v1',
      disclaimer: json['disclaimer'] as String? ?? '',
    );
  }
}

class HealthScreeningResult {
  const HealthScreeningResult({required this.intelligence, this.assessment});

  final IntelligenceResult intelligence;
  final HealthAssessment? assessment;

  factory HealthScreeningResult.fromJson(Map<String, dynamic> json) {
    final intelligence = IntelligenceResult.fromJson(json);
    HealthAssessment? assessment;
    if (intelligence.result.isNotEmpty) {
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
