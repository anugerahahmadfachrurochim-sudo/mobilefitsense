enum BreathingPattern {
  box('breathing_box', inhale: 4, holdIn: 4, exhale: 4, holdOut: 4),
  relax478('breathing_478', inhale: 4, holdIn: 7, exhale: 8, holdOut: 0),
  coherent('breathing_coherent', inhale: 5, holdIn: 0, exhale: 5, holdOut: 0);

  const BreathingPattern(
    this.apiValue, {
    required this.inhale,
    required this.holdIn,
    required this.exhale,
    required this.holdOut,
  });

  final String apiValue;
  final int inhale;
  final int holdIn;
  final int exhale;
  final int holdOut;

  int get cycleSeconds => inhale + holdIn + exhale + holdOut;
}

class MindfulnessSession {
  const MindfulnessSession({
    required this.id,
    required this.kind,
    required this.title,
    required this.durationSeconds,
    this.cycles = 0,
    this.stressBefore,
    this.stressAfter,
    this.mood,
    this.note,
    this.source = 'manual',
    this.startedAt,
  });

  final String id;
  final String kind;
  final String title;
  final int durationSeconds;
  final int cycles;
  final int? stressBefore;
  final int? stressAfter;
  final String? mood;
  final String? note;
  final String source;
  final DateTime? startedAt;

  int get durationMinutes => (durationSeconds / 60).round().clamp(1, 120);

  factory MindfulnessSession.fromJson(Map<String, dynamic> json) {
    return MindfulnessSession(
      id: (json['id'] ?? '').toString(),
      kind: (json['kind'] ?? 'breathing_box').toString(),
      title: (json['title'] ?? '').toString(),
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      cycles: (json['cycles'] as num?)?.toInt() ?? 0,
      stressBefore: (json['stressBefore'] as num?)?.toInt(),
      stressAfter: (json['stressAfter'] as num?)?.toInt(),
      mood: json['mood']?.toString(),
      note: json['note']?.toString(),
      source: (json['source'] ?? 'manual').toString(),
      startedAt: DateTime.tryParse(json['startedAt']?.toString() ?? ''),
    );
  }
}

class MindfulnessSessionInput {
  const MindfulnessSessionInput({
    required this.kind,
    required this.title,
    required this.durationSeconds,
    this.cycles = 0,
    this.stressBefore,
    this.stressAfter,
    this.mood,
    this.note,
    this.source = 'manual',
    this.startedAt,
  });

  final String kind;
  final String title;
  final int durationSeconds;
  final int cycles;
  final int? stressBefore;
  final int? stressAfter;
  final String? mood;
  final String? note;
  final String source;
  final DateTime? startedAt;

  Map<String, dynamic> toJson() => {
    'kind': kind,
    'title': title,
    'durationSeconds': durationSeconds,
    'cycles': cycles,
    if (stressBefore != null) 'stressBefore': stressBefore,
    if (stressAfter != null) 'stressAfter': stressAfter,
    if (mood != null && mood!.isNotEmpty) 'mood': mood,
    if (note != null && note!.trim().isNotEmpty) 'note': note!.trim(),
    'source': source,
    if (startedAt != null) 'startedAt': startedAt!.toUtc().toIso8601String(),
  };
}

class MindfulnessSummary {
  const MindfulnessSummary({
    this.days = 7,
    this.sessionsCount = 0,
    this.todayMinutes = 0,
    this.totalMinutes = 0,
    this.streakDays = 0,
    this.averageStressReduction,
    this.sessions = const [],
  });

  final int days;
  final int sessionsCount;
  final int todayMinutes;
  final int totalMinutes;
  final int streakDays;
  final double? averageStressReduction;
  final List<MindfulnessSession> sessions;

  factory MindfulnessSummary.fromJson(Map<String, dynamic> json) {
    final raw = json['sessions'];
    return MindfulnessSummary(
      days: (json['days'] as num?)?.toInt() ?? 7,
      sessionsCount: (json['sessionsCount'] as num?)?.toInt() ?? 0,
      todayMinutes: (json['todayMinutes'] as num?)?.toInt() ?? 0,
      totalMinutes: (json['totalMinutes'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      averageStressReduction: (json['averageStressReduction'] as num?)
          ?.toDouble(),
      sessions: raw is List
          ? raw
                .whereType<Map<String, dynamic>>()
                .map(MindfulnessSession.fromJson)
                .toList(growable: false)
          : const [],
    );
  }
}
