import '../../../data/models/intelligence_result.dart';

/// One ML prediction for a live activity session.
///
/// Every value comes from backendfitsense: the rules-based fitness baseline
/// and the trained-model section of the intelligence envelope. Nothing here
/// is computed on the device.
class ActivityMlPrediction {
  const ActivityMlPrediction({
    required this.intelligence,
    this.calories,
    this.performanceScore,
    this.intensity,
    this.recommendation,
  });

  /// Full envelope from `POST /api/intelligence/analyze`, kept so the UI can
  /// show status, confidence, data quality, and limitations next to the
  /// prediction.
  final IntelligenceResult intelligence;

  /// Model calorie estimate in kcal, when the ML service served one.
  final double? calories;

  /// Model fitness score (0-100 scale as produced by the ML service).
  final double? performanceScore;

  /// `light`, `moderate`, `high`, or a rules value such as `vigorous`.
  final String? intensity;

  /// Localized recommendation text from the ML service.
  final String? recommendation;

  String get status => intelligence.status;

  String get dataQuality => intelligence.dataQuality;

  double get confidence => intelligence.confidence;

  String? get modelVersion => intelligence.models['modelVersion'] as String?;

  factory ActivityMlPrediction.fromIntelligence(
    IntelligenceResult intelligence,
  ) {
    final predictions = intelligence.models['predictions'];
    final models = predictions is Map<String, dynamic>
        ? predictions
        : const <String, dynamic>{};
    final rules = intelligence.result['fitness'];
    return ActivityMlPrediction(
      intelligence: intelligence,
      calories: _value(models['calories']),
      performanceScore: _value(models['fitness']),
      intensity:
          _label(models['intensity']) ??
          (rules is Map ? rules['intensity'] as String? : null),
      recommendation: _firstRecommendation(
        intelligence.models['recommendations'],
      ),
    );
  }

  static double? _value(Object? source) {
    if (source is! Map) return null;
    final value = source['value'];
    return value is num ? value.toDouble() : null;
  }

  static String? _label(Object? source) {
    if (source is! Map) return null;
    final label = source['label'];
    return label is String ? label : null;
  }

  static String? _firstRecommendation(Object? source) {
    if (source is! List || source.isEmpty) return null;
    final first = source.first;
    if (first is! Map) return null;
    final text = first['text'];
    return text is String ? text : null;
  }
}
