class SleepSession {
  const SleepSession({
    required this.id,
    required this.bedtime,
    required this.wakeTime,
    required this.durationMinutes,
    required this.qualityScore,
    this.smartWakeWindowMinutes = 30,
    this.awakenings = 0,
    this.deepMinutes,
    this.remMinutes,
    this.lightMinutes,
    this.note,
    this.source = 'manual',
    this.createdAt,
  });

  final String id;
  final DateTime bedtime;
  final DateTime wakeTime;
  final int durationMinutes;
  final int qualityScore;
  final int smartWakeWindowMinutes;
  final int awakenings;
  final int? deepMinutes;
  final int? remMinutes;
  final int? lightMinutes;
  final String? note;
  final String source;
  final DateTime? createdAt;

  String get durationLabel {
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return '${h}h ${m}m';
  }

  factory SleepSession.fromJson(Map<String, dynamic> json) {
    final wake =
        DateTime.tryParse(json['wakeTime']?.toString() ?? '') ??
        DateTime.now().toUtc();
    final duration = (json['durationMinutes'] as num?)?.toInt() ?? 0;
    final bed =
        DateTime.tryParse(json['bedtime']?.toString() ?? '') ??
        wake.subtract(Duration(minutes: duration));
    return SleepSession(
      id: (json['id'] ?? '').toString(),
      bedtime: bed,
      wakeTime: wake,
      durationMinutes: duration,
      qualityScore: (json['qualityScore'] as num?)?.toInt() ?? 0,
      smartWakeWindowMinutes:
          (json['smartWakeWindowMinutes'] as num?)?.toInt() ?? 30,
      awakenings: (json['awakenings'] as num?)?.toInt() ?? 0,
      deepMinutes: (json['deepMinutes'] as num?)?.toInt(),
      remMinutes: (json['remMinutes'] as num?)?.toInt(),
      lightMinutes: (json['lightMinutes'] as num?)?.toInt(),
      note: json['note']?.toString(),
      source: (json['source'] ?? 'manual').toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    );
  }
}

class SleepSessionInput {
  const SleepSessionInput({
    required this.bedtime,
    required this.wakeTime,
    required this.durationMinutes,
    this.smartWakeWindowMinutes = 30,
    this.awakenings = 0,
    this.qualityScore,
    this.note,
    this.source = 'manual',
  });

  final DateTime bedtime;
  final DateTime wakeTime;
  final int durationMinutes;
  final int smartWakeWindowMinutes;
  final int awakenings;
  final int? qualityScore;
  final String? note;
  final String source;

  Map<String, dynamic> toJson() => {
    'bedtime': bedtime.toUtc().toIso8601String(),
    'wakeTime': wakeTime.toUtc().toIso8601String(),
    'durationMinutes': durationMinutes,
    'smartWakeWindowMinutes': smartWakeWindowMinutes,
    'awakenings': awakenings,
    if (qualityScore != null) 'qualityScore': qualityScore,
    if (note != null && note!.trim().isNotEmpty) 'note': note!.trim(),
    'source': source,
  };
}

class SleepSummary {
  const SleepSummary({
    this.days = 7,
    this.sessionsCount = 0,
    this.averageDurationMinutes = 0,
    this.averageQualityScore = 0,
    this.consistencyScore = 0,
    this.recommendedSmartWakeWindowMinutes = 30,
    this.latest,
    this.sessions = const [],
  });

  final int days;
  final int sessionsCount;
  final int averageDurationMinutes;
  final int averageQualityScore;
  final int consistencyScore;
  final int recommendedSmartWakeWindowMinutes;
  final SleepSession? latest;
  final List<SleepSession> sessions;

  factory SleepSummary.fromJson(Map<String, dynamic> json) {
    final rawSessions = json['sessions'];
    final sessions = rawSessions is List
        ? rawSessions
              .whereType<Map<String, dynamic>>()
              .map(SleepSession.fromJson)
              .toList(growable: false)
        : const <SleepSession>[];
    final latestRaw = json['latest'];
    return SleepSummary(
      days: (json['days'] as num?)?.toInt() ?? 7,
      sessionsCount: (json['sessionsCount'] as num?)?.toInt() ?? sessions.length,
      averageDurationMinutes:
          (json['averageDurationMinutes'] as num?)?.toInt() ?? 0,
      averageQualityScore: (json['averageQualityScore'] as num?)?.toInt() ?? 0,
      consistencyScore: (json['consistencyScore'] as num?)?.toInt() ?? 0,
      recommendedSmartWakeWindowMinutes:
          (json['recommendedSmartWakeWindowMinutes'] as num?)?.toInt() ?? 30,
      latest: latestRaw is Map<String, dynamic>
          ? SleepSession.fromJson(latestRaw)
          : (sessions.isNotEmpty ? sessions.first : null),
      sessions: sessions,
    );
  }
}

/// Transparent local sleep quality score matching backend `SleepService`.
int computeSleepQualityScore(int durationMinutes, int awakenings) {
  final double durationScore;
  if (durationMinutes >= 420 && durationMinutes <= 540) {
    durationScore = 100.0;
  } else if (durationMinutes < 420) {
    durationScore = (durationMinutes / 420.0 * 100.0).clamp(20.0, 100.0);
  } else {
    final excess = durationMinutes - 540.0;
    durationScore = (100.0 - (excess / 180.0) * 35.0).clamp(60.0, 100.0);
  }
  final penalty = (awakenings.clamp(0, 100) * 7.0).clamp(0.0, 35.0);
  return (durationScore - penalty).clamp(0.0, 100.0).round();
}
