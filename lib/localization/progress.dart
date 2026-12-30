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
  'progress.active_minutes': 'Menit aktif',
  'progress.sessions': 'Sesi',
  'progress.average_heart_rate': 'Detak rata-rata',
  'progress.ml_prediction': 'Prediksi ML',
  'progress.show_all': 'Tampilkan semua',
  'progress.weekday_initials': 'S,S,R,K,J,S,M',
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
  'progress.active_minutes': 'Active minutes',
  'progress.sessions': 'Sessions',
  'progress.average_heart_rate': 'Average heart rate',
  'progress.ml_prediction': 'ML prediction',
  'progress.show_all': 'Show all',
  'progress.weekday_initials': 'M,T,W,T,F,S,S',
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
  String get activeMinutesLabel =>
      _text('progress.active_minutes', progressId, progressEn);
  String get sessions => _text('progress.sessions', progressId, progressEn);
  String get averageHeartRate =>
      _text('progress.average_heart_rate', progressId, progressEn);
  String get mlPrediction =>
      _text('progress.ml_prediction', progressId, progressEn);
  String get showAll => _text('progress.show_all', progressId, progressEn);
  String weekdayInitial(int weekday) {
    final items = _text(
      'progress.weekday_initials',
      progressId,
      progressEn,
    ).split(',');
    final index = (weekday - 1).clamp(0, items.length - 1);
    return items[index];
  }
}
