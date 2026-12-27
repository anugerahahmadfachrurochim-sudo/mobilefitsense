class AdaptiveGoalRoutine {
  const AdaptiveGoalRoutine({
    required this.sessionsPerDay,
    required this.sessionsPerWeek,
    required this.minutesPerSession,
    required this.restDaysPerWeek,
    required this.focus,
  });

  final int sessionsPerDay;
  final int sessionsPerWeek;
  final int minutesPerSession;
  final int restDaysPerWeek;
  final String focus;

  static AdaptiveGoalRoutine? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    int? i(String k) => (json[k] as num?)?.toInt();
    final spd = i('sessionsPerDay');
    final spw = i('sessionsPerWeek');
    final mps = i('minutesPerSession');
    if (spd == null || spw == null || mps == null) return null;
    return AdaptiveGoalRoutine(
      sessionsPerDay: spd.clamp(1, 3),
      sessionsPerWeek: spw.clamp(1, 7),
      minutesPerSession: mps.clamp(10, 180),
      restDaysPerWeek: (i('restDaysPerWeek') ?? (7 - spw)).clamp(0, 6),
      focus: (json['focus'] as String?) ?? 'general',
    );
  }
}

class AdaptiveGoalRisk {
  const AdaptiveGoalRisk({required this.key, required this.level});
  final String key;
  final String level;
}

class AdaptiveGoalActionStep {
  const AdaptiveGoalActionStep({required this.key, this.params = ''});
  final String key;
  final String params;
}

class AdaptiveGoalRecommendation {
  const AdaptiveGoalRecommendation({
    required this.goal,
    required this.confidence,
    required this.reasons,
    required this.sources,
    required this.missingFields,
    this.engine = 'rules',
    this.measurements = const <String, String>{},
    this.scores = const <String, double>{},
    this.routine,
    this.healthRisks = const <AdaptiveGoalRisk>[],
    this.actionSteps = const <AdaptiveGoalActionStep>[],
  });

  final String? goal;
  final double confidence;
  final List<String> reasons;
  final List<String> sources;
  final List<String> missingFields;
  /// 'ml_hybrid_v1' when produced by ML service, 'rules' for local BMI rules.
  final String engine;
  /// Human-readable body measurements used (label -> value).
  final Map<String, String> measurements;
  /// Per-goal scores from ML engine (goal -> score).
  final Map<String, double> scores;
  /// Recommended routine (sessions/day, sessions/week) from ML/rules.
  final AdaptiveGoalRoutine? routine;
  /// Health risk indicators (not a diagnosis).
  final List<AdaptiveGoalRisk> healthRisks;
  /// Action steps for the selected goal.
  final List<AdaptiveGoalActionStep> actionSteps;

  bool get isMlDriven => engine != 'rules';
  bool get hasGoal => goal != null && goal!.isNotEmpty;
  String get confidencePercentage => '${(confidence * 100).round()}%';
}
