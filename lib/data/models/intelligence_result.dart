class IntelligenceResult {
  const IntelligenceResult({
    required this.result,
    required this.status,
    required this.confidence,
    required this.dataQuality,
    required this.sources,
    required this.observedAt,
    required this.generatedAt,
    required this.modelVersion,
    required this.ruleVersion,
    required this.explanationKeys,
    required this.limitationKeys,
    required this.safetyFlagKeys,
    this.models = const {},
  });

  final Map<String, dynamic> result;
  final String status;
  final double confidence;
  final String dataQuality;
  final List<String> sources;
  final DateTime? observedAt;
  final DateTime? generatedAt;
  final String? modelVersion;
  final String? ruleVersion;
  final List<String> explanationKeys;
  final List<String> limitationKeys;
  final List<String> safetyFlagKeys;

  /// Trained-model section (`modelVersion`, `predictions`, `recommendations`)
  /// when the ML service served one; empty for rules-only responses.
  final Map<String, dynamic> models;

  factory IntelligenceResult.fromJson(Map<String, dynamic> json) {
    final rawResult = json['result'];
    final rawSources = json['sources'];
    final rawExplanations = json['explanationKeys'];
    final rawLimitations = json['limitationKeys'];
    final rawSafety = json['safetyFlagKeys'];
    final rawModels = json['models'];
    return IntelligenceResult(
      result: rawResult is Map
          ? Map<String, dynamic>.from(rawResult)
          : const <String, dynamic>{},
      status: json['status'] is String ? json['status'] as String : 'invalid',
      confidence: _number(json['confidence']),
      dataQuality: json['dataQuality'] is String
          ? json['dataQuality'] as String
          : 'insufficient',
      sources: _strings(rawSources),
      observedAt: _date(json['observedAt']),
      generatedAt: _date(json['generatedAt']),
      modelVersion: json['modelVersion'] is String
          ? json['modelVersion'] as String
          : null,
      ruleVersion: json['ruleVersion'] is String
          ? json['ruleVersion'] as String
          : null,
      explanationKeys: _strings(rawExplanations),
      limitationKeys: _strings(rawLimitations),
      safetyFlagKeys: _strings(rawSafety),
      models: rawModels is Map
          ? Map<String, dynamic>.from(rawModels)
          : const <String, dynamic>{},
    );
  }

  static double _number(Object? value) {
    if (value is num && value.isFinite) {
      return value.toDouble().clamp(0, 1);
    }
    return 0;
  }

  static List<String> _strings(Object? value) {
    if (value is! List) return const [];
    return value.whereType<String>().toList(growable: false);
  }

  static DateTime? _date(Object? value) {
    if (value is! String) return null;
    return DateTime.tryParse(value);
  }
}
