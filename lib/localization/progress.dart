part of 'app_localizations.dart';

// Progress text.

const Map<String, String> progressId = {
  'progress.progress_summary': 'Ringkasan progres',
  'progress.this_week': 'Minggu ini',
  'progress.consistency': 'Konsistensi',
  'progress.completed': 'Selesai',
  'progress.calories': 'Kalori',
  'progress.active_days': 'Hari aktif',
  'progress.goal': 'target',
  'progress.weekly_activity': 'Aktivitas mingguan',
  'progress.keep_going':
      'Pertahankan ritmemu. Konsistensi mengalahkan intensitas sesaat.',
};

const Map<String, String> progressEn = {
  'progress.progress_summary': 'Progress summary',
  'progress.this_week': 'This week',
  'progress.consistency': 'Consistency',
  'progress.completed': 'Completed',
  'progress.calories': 'Calories',
  'progress.active_days': 'Active days',
  'progress.goal': 'goal',
  'progress.weekly_activity': 'Weekly activity',
  'progress.keep_going':
      'Keep your rhythm. Consistency beats occasional intensity.',
};

extension ProgressText on AppLocalizations {
  String get progressSummary =>
      _text('progress.progress_summary', progressId, progressEn);
  String get thisWeek => _text('progress.this_week', progressId, progressEn);
  String get consistency =>
      _text('progress.consistency', progressId, progressEn);
  String get completed => _text('progress.completed', progressId, progressEn);
  String get calories => _text('progress.calories', progressId, progressEn);
  String get activeDays =>
      _text('progress.active_days', progressId, progressEn);
  String get goal => _text('progress.goal', progressId, progressEn);
  String get weeklyActivity =>
      _text('progress.weekly_activity', progressId, progressEn);
  String get keepGoing => _text('progress.keep_going', progressId, progressEn);
}
