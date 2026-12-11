enum ActivityKind {
  walking,
  running,
  cycling,
  swimming,
  strength,
  yoga,
  workout,
  other,
}

class ActivityRecord {
  const ActivityRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.startedAt,
    required this.durationMinutes,
    required this.calories,
    this.averageHeartRate,
    this.source = 'manual',
  });

  final String id;
  final ActivityKind kind;
  final String title;
  final DateTime startedAt;
  final int durationMinutes;
  final double calories;
  final int? averageHeartRate;
  final String source;

  factory ActivityRecord.fromJson(Map<String, dynamic> json) {
    return ActivityRecord(
      id: json['id'] as String? ?? '',
      kind: _activityKind((json['kind'] ?? json['activityType']) as String?),
      title: json['title'] as String? ?? '',
      startedAt:
          DateTime.tryParse(json['startedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      averageHeartRate: (json['averageHeartRate'] as num?)?.toInt(),
      source: json['source'] as String? ?? 'manual',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'activityType': kind.name,
    'title': title,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'durationMinutes': durationMinutes,
    'calories': calories,
    if (averageHeartRate != null) 'averageHeartRate': averageHeartRate,
    'source': source,
  };
}

class ActivityOverview {
  const ActivityOverview({
    this.totalMinutes = 0,
    this.calories = 0,
    this.activities = const [],
  });

  final int totalMinutes;
  final double calories;
  final List<ActivityRecord> activities;

  factory ActivityOverview.fromJson(Map<String, dynamic> json) {
    return ActivityOverview(
      totalMinutes: (json['totalMinutes'] as num?)?.toInt() ?? 0,
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      activities: _records(json['activities']),
    );
  }

  Map<String, dynamic> toJson() => {
    'totalMinutes': totalMinutes,
    'calories': calories,
    'activities': activities.map((item) => item.toJson()).toList(),
  };
}

class ActivityLogInput {
  const ActivityLogInput({
    required this.kind,
    required this.title,
    required this.startedAt,
    required this.durationMinutes,
    this.calories,
    this.averageHeartRate,
    this.distanceMeters,
    this.elevationGainMeters,
    this.route,
  });

  final ActivityKind kind;
  final String title;
  final DateTime startedAt;
  final int durationMinutes;
  final double? calories;
  final int? averageHeartRate;
  final double? distanceMeters;
  final double? elevationGainMeters;
  final List<Map<String, double>>? route;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'activityType': kind.name,
    'title': title,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'durationMinutes': durationMinutes,
    if (calories != null) 'calories': calories,
    if (averageHeartRate != null) 'averageHeartRate': averageHeartRate,
    if (distanceMeters != null) 'distanceMeters': distanceMeters,
    if (elevationGainMeters != null) 'elevationGainMeters': elevationGainMeters,
    if (route != null) 'route': route,
  };
}

class LiveActivitySession {
  const LiveActivitySession({
    required this.kind,
    required this.startedAt,
    this.isPaused = false,
    this.elapsed = Duration.zero,
    this.distanceMeters = 0,
    this.elevationGainMeters = 0,
    this.calories = 0,
    this.route = const [],
  });

  final ActivityKind kind;
  final DateTime startedAt;
  final bool isPaused;
  final Duration elapsed;
  final double distanceMeters;
  final double elevationGainMeters;
  final double calories;
  final List<Map<String, double>> route;

  double get paceSecondsPerKm =>
      distanceMeters <= 0 ? 0 : elapsed.inSeconds / (distanceMeters / 1000);
  double get speedKmh =>
      elapsed.inSeconds <= 0 ? 0 : distanceMeters / elapsed.inSeconds * 3.6;
  double get distanceKilometers => distanceMeters / 1000;
  String get distanceLabel => distanceMeters < 1000
      ? '${distanceMeters.round()} m'
      : '${distanceKilometers.toStringAsFixed(2)} km';
  String get paceLabel {
    if (paceSecondsPerKm <= 0 || !paceSecondsPerKm.isFinite) return '-- /km';
    final total = paceSecondsPerKm.round();
    return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')} /km';
  }
  double get caloriesPerMinute => switch (kind) {
    ActivityKind.cycling => 9,
    ActivityKind.running => 12,
    ActivityKind.workout => 10,
    ActivityKind.walking => 5,
    _ => 7,
  };

  LiveActivitySession copyWith({
    bool? isPaused,
    Duration? elapsed,
    double? distanceMeters,
    double? elevationGainMeters,
    double? calories,
    List<Map<String, double>>? route,
  }) {
    return LiveActivitySession(
      kind: kind,
      startedAt: startedAt,
      isPaused: isPaused ?? this.isPaused,
      elapsed: elapsed ?? this.elapsed,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      elevationGainMeters: elevationGainMeters ?? this.elevationGainMeters,
      calories: calories ?? this.calories,
      route: route ?? this.route,
    );
  }
}

ActivityKind _activityKind(String? value) => switch (value) {
  'walking' => ActivityKind.walking,
  'running' => ActivityKind.running,
  'cycling' => ActivityKind.cycling,
  'swimming' => ActivityKind.swimming,
  'strength' => ActivityKind.strength,
  'yoga' => ActivityKind.yoga,
  'workout' => ActivityKind.workout,
  _ => ActivityKind.other,
};

List<ActivityRecord> _records(Object? value) {
  if (value is! List) return const [];
  return value
      .whereType<Map<String, dynamic>>()
      .map(ActivityRecord.fromJson)
      .toList(growable: false);
}
