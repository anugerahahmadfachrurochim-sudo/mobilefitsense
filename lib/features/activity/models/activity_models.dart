enum ActivityKind {
  walking,
  outdoorWalking,
  jogging,
  running,
  outdoorRunning,
  nordicWalking,
  hiking,
  cycling,
  roadCycling,
  mountainBiking,
  indoorWalking,
  indoorRunning,
  elliptical,
  stairStepper,
  fitness,
  gym,
  homeWorkout,
  swimming,
  strength,
  yoga,
  workout,
  other;

  /// Wire value shared with the backend and the ML observation schema.
  String get apiValue => switch (this) {
    ActivityKind.homeWorkout => 'home_workout',
    ActivityKind.outdoorWalking => 'outdoor_walking',
    ActivityKind.outdoorRunning => 'outdoor_running',
    ActivityKind.nordicWalking => 'nordic_walking',
    ActivityKind.roadCycling => 'road_cycling',
    ActivityKind.mountainBiking => 'mountain_biking',
    ActivityKind.indoorWalking => 'indoor_walking',
    ActivityKind.indoorRunning => 'indoor_running',
    ActivityKind.stairStepper => 'stair_stepper',
    _ => name,
  };

  bool get isCycling =>
      this == ActivityKind.cycling ||
      this == ActivityKind.roadCycling ||
      this == ActivityKind.mountainBiking;

  bool get isOutdoor => switch (this) {
    ActivityKind.walking ||
    ActivityKind.outdoorWalking ||
    ActivityKind.jogging ||
    ActivityKind.running ||
    ActivityKind.outdoorRunning ||
    ActivityKind.nordicWalking ||
    ActivityKind.hiking ||
    ActivityKind.cycling ||
    ActivityKind.roadCycling ||
    ActivityKind.mountainBiking => true,
    _ => false,
  };

  static ActivityKind fromApi(String? value) => _activityKind(value);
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
    'kind': kind.apiValue,
    'activityType': kind.apiValue,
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
    this.source = 'manual',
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
  final String source;

  Map<String, dynamic> toJson() => {
    'kind': kind.apiValue,
    'activityType': kind.apiValue,
    'title': title,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'durationMinutes': durationMinutes,
    if (calories != null) 'calories': calories,
    if (averageHeartRate != null) 'averageHeartRate': averageHeartRate,
    if (distanceMeters != null) 'distanceMeters': distanceMeters,
    if (elevationGainMeters != null) 'elevationGainMeters': elevationGainMeters,
    if (route != null) 'route': route,
    'source': source,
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
    this.elevationLossMeters = 0,
    this.maxSpeedKmh = 0,
    this.calories = 0,
    this.route = const [],
    this.splits = const [],
  });

  final ActivityKind kind;
  final DateTime startedAt;
  final bool isPaused;
  final Duration elapsed;
  final double distanceMeters;
  final double elevationGainMeters;
  final double elevationLossMeters;
  final double maxSpeedKmh;
  final double calories;
  final List<Map<String, double>> route;

  /// Duration of each completed kilometer.
  final List<Duration> splits;

  double get distanceKilometers => distanceMeters / 1000;

  double get paceSecondsPerKm =>
      distanceMeters <= 0 ? 0 : elapsed.inSeconds / distanceKilometers;

  double get speedKmh =>
      elapsed.inSeconds <= 0 ? 0 : distanceMeters / elapsed.inSeconds * 3.6;

  double get averageSpeedKmh => speedKmh;

  String get distanceLabel => distanceMeters < 1000
      ? '${distanceMeters.round()} m'
      : '${distanceKilometers.toStringAsFixed(2)} km';

  String get distanceMetersLabel => '${distanceMeters.round()} m';

  String get distanceKilometersLabel =>
      '${distanceKilometers.toStringAsFixed(2)} km';

  String get paceLabel {
    final seconds = paceSecondsPerKm;
    if (seconds <= 0 || !seconds.isFinite) return '--:-- /km';
    final total = seconds.round();
    return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')} /km';
  }

  String get speedLabel => '${speedKmh.toStringAsFixed(1)} km/h';

  String get maxSpeedLabel => '${maxSpeedKmh.toStringAsFixed(1)} km/h';

  String get elevationGainLabel => '${elevationGainMeters.round()} m';

  String get elevationLossLabel => '${elevationLossMeters.round()} m';

  Duration get averageSplit {
    if (splits.isEmpty) return Duration.zero;
    final total = splits.fold<int>(0, (sum, split) => sum + split.inSeconds);
    return Duration(seconds: total ~/ splits.length);
  }

  double get caloriesPerMinute => switch (kind) {
    ActivityKind.cycling => 9,
    ActivityKind.roadCycling || ActivityKind.mountainBiking => 10,
    ActivityKind.running || ActivityKind.outdoorRunning => 12,
    ActivityKind.indoorRunning => 11,
    ActivityKind.jogging => 10,
    ActivityKind.workout => 10,
    ActivityKind.walking || ActivityKind.outdoorWalking => 5,
    ActivityKind.indoorWalking => 4,
    ActivityKind.hiking => 7,
    ActivityKind.nordicWalking => 6,
    ActivityKind.elliptical => 7,
    ActivityKind.stairStepper => 8,
    ActivityKind.fitness => 8,
    ActivityKind.gym => 8,
    ActivityKind.homeWorkout => 9,
    _ => 7,
  };

  LiveActivitySession copyWith({
    bool? isPaused,
    Duration? elapsed,
    double? distanceMeters,
    double? elevationGainMeters,
    double? elevationLossMeters,
    double? maxSpeedKmh,
    double? calories,
    List<Map<String, double>>? route,
    List<Duration>? splits,
  }) {
    return LiveActivitySession(
      kind: kind,
      startedAt: startedAt,
      isPaused: isPaused ?? this.isPaused,
      elapsed: elapsed ?? this.elapsed,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      elevationGainMeters: elevationGainMeters ?? this.elevationGainMeters,
      elevationLossMeters: elevationLossMeters ?? this.elevationLossMeters,
      maxSpeedKmh: maxSpeedKmh ?? this.maxSpeedKmh,
      calories: calories ?? this.calories,
      route: route ?? this.route,
      splits: splits ?? this.splits,
    );
  }
}

ActivityKind _activityKind(String? value) => switch (value) {
  'walking' => ActivityKind.walking,
  'outdoor_walking' || 'outdoorWalking' => ActivityKind.outdoorWalking,
  'jogging' => ActivityKind.jogging,
  'running' => ActivityKind.running,
  'outdoor_running' || 'outdoorRunning' => ActivityKind.outdoorRunning,
  'nordic_walking' || 'nordicWalking' => ActivityKind.nordicWalking,
  'hiking' => ActivityKind.hiking,
  'road_cycling' || 'roadCycling' => ActivityKind.roadCycling,
  'mountain_biking' || 'mountainBiking' => ActivityKind.mountainBiking,
  'indoor_walking' || 'indoorWalking' => ActivityKind.indoorWalking,
  'indoor_running' || 'indoorRunning' => ActivityKind.indoorRunning,
  'elliptical' => ActivityKind.elliptical,
  'stair_stepper' || 'stairStepper' => ActivityKind.stairStepper,
  'cycling' => ActivityKind.cycling,
  'fitness' => ActivityKind.fitness,
  'gym' => ActivityKind.gym,
  'home_workout' || 'homeWorkout' => ActivityKind.homeWorkout,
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
