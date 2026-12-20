part of 'app_localizations.dart';

// History hub text.

const Map<String, String> historyId = {
  'history.title': 'Riwayat',
  'history.subtitle': 'Semua data yang pernah tercatat.',
  'history.tab_health': 'Kesehatan',
  'history.tab_body': 'Tubuh',
  'history.tab_symptoms': 'Gejala',
  'history.tab_goals': 'Target',
  'history.sleep': 'Tidur',
  'history.metric_resting_heart_rate': 'Detak istirahat',
  'history.metric_weight': 'Berat badan',
  'history.empty_message': 'Belum ada riwayat di bagian ini.',
  'history.conditions': 'Kemungkinan kondisi',
  'history.red_flags': 'Tanda bahaya',
  'history.recommendations': 'Rekomendasi',
  'history.updated_at': 'Diperbarui',
  'history.value': 'Nilai',
  'history.started_at': 'Mulai',
  'history.finished_at': 'Selesai',
};

const Map<String, String> historyEn = {
  'history.title': 'History',
  'history.subtitle': 'Everything you have logged.',
  'history.tab_health': 'Health',
  'history.tab_body': 'Body',
  'history.tab_symptoms': 'Symptoms',
  'history.tab_goals': 'Targets',
  'history.sleep': 'Sleep',
  'history.metric_resting_heart_rate': 'Resting heart rate',
  'history.metric_weight': 'Body weight',
  'history.empty_message': 'No history in this section yet.',
  'history.conditions': 'Possible conditions',
  'history.red_flags': 'Red flags',
  'history.recommendations': 'Recommendations',
  'history.updated_at': 'Updated',
  'history.value': 'Value',
  'history.started_at': 'Started',
  'history.finished_at': 'Finished',
};

extension HistoryText on AppLocalizations {
  String get history => _text('history.title', historyId, historyEn);
  String get historySubtitle =>
      _text('history.subtitle', historyId, historyEn);
  String get historyTabHealth =>
      _text('history.tab_health', historyId, historyEn);
  String get historyTabBody => _text('history.tab_body', historyId, historyEn);
  String get historyTabSymptoms =>
      _text('history.tab_symptoms', historyId, historyEn);
  String get historyTabGoals =>
      _text('history.tab_goals', historyId, historyEn);
  String get historySleep => _text('history.sleep', historyId, historyEn);
  String get historyMetricRestingHeartRate =>
      _text('history.metric_resting_heart_rate', historyId, historyEn);
  String get historyMetricWeight =>
      _text('history.metric_weight', historyId, historyEn);
  String get historyEmptyMessage =>
      _text('history.empty_message', historyId, historyEn);
  String get historyConditions =>
      _text('history.conditions', historyId, historyEn);
  String get historyRedFlags =>
      _text('history.red_flags', historyId, historyEn);
  String get historyRecommendations =>
      _text('history.recommendations', historyId, historyEn);
  String get historyUpdatedAt =>
      _text('history.updated_at', historyId, historyEn);
  String get historyValue => _text('history.value', historyId, historyEn);
  String get historyStartedAt =>
      _text('history.started_at', historyId, historyEn);
  String get historyFinishedAt =>
      _text('history.finished_at', historyId, historyEn);
}
