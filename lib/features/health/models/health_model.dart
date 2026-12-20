enum HealthAlertSeverity { info, normal, high, emergency }

class HealthSummaryModel {
  const HealthSummaryModel({
    required this.date,
    required this.restingHeartRate,
    required this.averageHeartRate,
    required this.minHeartRate,
    required this.maxHeartRate,
    required this.readingsCount,
    required this.source,
    required this.lastMeasuredAt,
    required this.alerts,
  });

  final DateTime date;
  final int? restingHeartRate;
  final int? averageHeartRate;
  final int? minHeartRate;
  final int? maxHeartRate;
  final int readingsCount;
  final String source;
  final DateTime? lastMeasuredAt;
  final List<HealthAlertModel> alerts;

  factory HealthSummaryModel.fromJson(Map<String, dynamic> json) {
    return HealthSummaryModel(
      date: _requiredDate(json['date']),
      restingHeartRate: (json['restingHeartRate'] as num?)?.toInt(),
      averageHeartRate: (json['averageHeartRate'] as num?)?.toInt(),
      minHeartRate: (json['minHeartRate'] as num?)?.toInt(),
      maxHeartRate: (json['maxHeartRate'] as num?)?.toInt(),
      readingsCount: (json['readingsCount'] as num?)?.toInt() ?? 0,
      source: json['source'] as String? ?? 'manual',
      lastMeasuredAt: _dateTime(json['lastMeasuredAt']),
      alerts: ((json['alerts'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(HealthAlertModel.fromJson)
          .toList(growable: false),
    );
  }
}

class HealthMeasurementModel {
  const HealthMeasurementModel({
    required this.id,
    required this.metric,
    required this.value,
    required this.unit,
    required this.source,
    this.recordedAt,
  });

  final String id;
  final String metric;
  final double value;
  final String unit;
  final String source;
  final DateTime? recordedAt;

  factory HealthMeasurementModel.fromJson(Map<String, dynamic> json) {
    return HealthMeasurementModel(
      id: json['id'] as String? ?? '',
      metric: json['metric'] as String? ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? '',
      source: json['source'] as String? ?? 'manual',
      recordedAt: _dateTime(json['recordedAt']),
    );
  }
}

class HealthAlertModel {
  const HealthAlertModel({
    required this.id,
    required this.category,
    required this.severity,
    required this.title,
    required this.message,
    required this.recommendedAction,
    required this.disclaimer,
    required this.detectedAt,
  });

  final String id;
  final String category;
  final HealthAlertSeverity severity;
  final String title;
  final String message;
  final String recommendedAction;
  final String disclaimer;
  final DateTime? detectedAt;

  factory HealthAlertModel.fromJson(Map<String, dynamic> json) {
    return HealthAlertModel(
      id: json['id'] as String? ?? '',
      category: json['category'] as String? ?? 'data_quality',
      severity: _severity(json['severity'] as String?),
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      recommendedAction: json['recommendedAction'] as String? ?? '',
      disclaimer: json['disclaimer'] as String? ?? '',
      detectedAt: _dateTime(json['detectedAt']),
    );
  }
}

HealthAlertSeverity _severity(String? value) => switch (value) {
  'emergency' => HealthAlertSeverity.emergency,
  'high' => HealthAlertSeverity.high,
  'info' => HealthAlertSeverity.info,
  _ => HealthAlertSeverity.normal,
};

DateTime? _dateTime(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

DateTime _requiredDate(Object? value) {
  if (value is String) {
    return DateTime.tryParse(value) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }
  return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}
