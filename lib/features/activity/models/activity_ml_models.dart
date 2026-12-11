class ActivityMlPrediction {
  const ActivityMlPrediction({
    required this.calories,
    required this.performanceScore,
    required this.intensity,
    required this.confidence,
    required this.recommendation,
    this.modelVersion = 'activity-ml-v1',
  });

  final double calories;
  final double performanceScore;
  final String intensity;
  final double confidence;
  final String recommendation;
  final String modelVersion;
}
