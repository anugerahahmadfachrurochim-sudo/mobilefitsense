class BodyMetric {
  const BodyMetric({
    required this.id,
    this.weightKg,
    this.bodyFatPercent,
    this.muscleMassKg,
    this.waistCm,
    this.measuredAt,
    this.source = 'manual',
  });

  final String id;
  final double? weightKg;
  final double? bodyFatPercent;
  final double? muscleMassKg;
  final double? waistCm;
  final DateTime? measuredAt;
  final String source;

  factory BodyMetric.fromJson(Map<String, dynamic> json) {
    return BodyMetric(
      id: json['id'] as String? ?? '',
      weightKg: (json['weightKg'] as num?)?.toDouble(),
      bodyFatPercent: (json['bodyFatPercent'] as num?)?.toDouble(),
      muscleMassKg: (json['muscleMassKg'] as num?)?.toDouble(),
      waistCm: (json['waistCm'] as num?)?.toDouble(),
      measuredAt: DateTime.tryParse(json['measuredAt'] as String? ?? ''),
      source: json['source'] as String? ?? 'manual',
    );
  }
}

class BodyMetricInput {
  const BodyMetricInput({
    this.weightKg,
    this.bodyFatPercent,
    this.muscleMassKg,
    this.waistCm,
    this.measuredAt,
  });

  final double? weightKg;
  final double? bodyFatPercent;
  final double? muscleMassKg;
  final double? waistCm;
  final DateTime? measuredAt;

  bool get hasValue =>
      weightKg != null ||
      bodyFatPercent != null ||
      muscleMassKg != null ||
      waistCm != null;

  Map<String, dynamic> toJson() => {
    if (weightKg != null) 'weightKg': weightKg,
    if (bodyFatPercent != null) 'bodyFatPercent': bodyFatPercent,
    if (muscleMassKg != null) 'muscleMassKg': muscleMassKg,
    if (waistCm != null) 'waistCm': waistCm,
    if (measuredAt != null)
      'measuredAt': measuredAt!.toUtc().toIso8601String(),
  };
}
