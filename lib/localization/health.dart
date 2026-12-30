part of 'app_localizations.dart';

// Health text.

const Map<String, String> healthId = {
  'health.summary': 'Ringkasan kesehatan',
  'health.sync_title': 'Sinkronisasi kesehatan',
  'health.sync_subtitle': 'Baca langkah, denyut jantung, tidur, dan kalori dari Health Connect atau Apple Health, lalu kirim ke FitSense.',
  'health.sync_source_note': 'Smartwatch (Galaxy Watch, Apple Watch, Garmin, dan lainnya) menyinkronkan data ke aplikasi kesehatan bawaan OS; FitSense membaca dari sana.',
  'health.sync_connect': 'Hubungkan',
  'health.sync_refresh': 'Muat ulang data',
  'health.sync_connected': 'Terhubung ke aplikasi kesehatan perangkat.',
  'health.sync_unavailable': 'Health Connect tidak tersedia di perangkat ini.',
  'health.sync_failed': 'Gagal membaca data kesehatan.',
  'health.sync_steps': 'Langkah',
  'health.sync_send': 'Kirim ke FitSense',
  'health.sync_sent': 'Data kesehatan terkirim ke FitSense.',
  'health.sync_send_failed': 'Gagal mengirim data ke FitSense.',
  'health.sync_empty': 'Belum ada data kesehatan hari ini.',
  'health.data_quality_title': 'Kualitas data',
  'health.data_quality_body':
      'Hasil di bawah berasal dari layanan ML dan aturan FitSense. Kualitas data rendah berarti hasilnya terbatas, bukan diagnosis.',
  'health.model_version': 'Versi model',
  'health.rule_version': 'Versi aturan',
  'health.recording_title': 'Pencatatan',
  'health.recording_body':
      'Masukkan data pada domain yang sesuai agar riwayat tetap terstruktur.',
  'health.resting_heart_rate': 'Denyut nadi istirahat',
  'health.last_measured': 'Terakhir diukur',
  'health.source': 'Sumber data',
  'health.readings_count': 'Jumlah pengukuran',
  'health.no_health_data': 'Belum ada data kesehatan',
  'health.no_health_data_message':
      'Catat pengukuran pertama untuk melihat tren jantungmu.',
  'health.add_measurement': 'Catat pengukuran',
  'health.save_measurement': 'Simpan pengukuran',
  'health.measurement_saved': 'Pengukuran tersimpan',
  'health.alerts': 'Peringatan kesehatan',
  'health.no_health_alerts': 'Tidak ada peringatan aktif',
  'health.no_health_alerts_message':
      'Backend belum menemukan pola yang perlu perhatian.',
  'health.sleep_minutes_label': 'Tidur (menit)',
  'health.and_heart': 'Kesehatan & jantung',
  'health.heart_rate_detail': 'Detail denyut nadi',
  'health.stale_health_data': 'Data mungkin tidak terbaru',
  'health.offline_cached_data':
      'Menampilkan data tersimpan. Periksa koneksi internetmu.',
  'health.pending_sync_writes.one': '{count} perubahan menunggu sinkronisasi.',
  'health.pending_sync_writes.other':
      '{count} perubahan menunggu sinkronisasi.',
  'health.measurement_queued':
      'Pengukuran disimpan dan akan dikirim saat online.',
  'health.changes_queued': 'Perubahan disimpan dan akan dikirim saat online.',
  'health.view_heart_rate': 'Lihat denyut nadi',
  'health.min_heart_rate_label': 'Denyut minimum',
  'health.max_heart_rate_label': 'Denyut maksimum',
  'health.heart_rate_detail_value': 'istirahat {resting} bpm · maks {max}',
  'health.source_manual': 'Input manual',
  'health.source_sensor': 'Sensor',
  'health.source_wearable': 'Wearable',
  'health.source_gps': 'GPS',
  'health.source_activity_sync': 'Sinkronisasi aktivitas',
  'health.source_glucometer': 'Glukometer',
  'health.source_ecg': 'ECG',
  'health.source_lab': 'Hasil lab',
  'health.source_integration': 'Integrasi',
  'health.source_body_metrics': 'Data tubuh',
  'health.source_activity': 'Aktivitas',
  'health.sync_disabled':
      'Sinkronisasi kesehatan sedang dinonaktifkan sementara.',
};

const Map<String, String> healthEn = {
  'health.summary': 'Health summary',
  'health.sync_title': 'Health sync',
  'health.sync_subtitle': 'Read steps, heart rate, sleep, and calories from Health Connect or Apple Health, then send them to FitSense.',
  'health.sync_source_note': 'Smartwatches (Galaxy Watch, Apple Watch, Garmin, and others) sync into the OS health app; FitSense reads from there.',
  'health.sync_connect': 'Connect',
  'health.sync_refresh': 'Refresh data',
  'health.sync_connected': 'Connected to the device health app.',
  'health.sync_unavailable': 'Health Connect is not available on this device.',
  'health.sync_failed': 'Failed to read health data.',
  'health.sync_steps': 'Steps',
  'health.sync_send': 'Send to FitSense',
  'health.sync_sent': 'Health data sent to FitSense.',
  'health.sync_send_failed': 'Failed to send data to FitSense.',
  'health.sync_empty': 'No health data today.',
  'health.data_quality_title': 'Data quality',
  'health.data_quality_body':
      'The result below comes from the FitSense ML and rules service. Low data quality means a limited result, not a diagnosis.',
  'health.model_version': 'Model version',
  'health.rule_version': 'Rule version',
  'health.recording_title': 'Recording',
  'health.recording_body':
      'Enter data in the right domain so the history stays structured.',
  'health.resting_heart_rate': 'Resting heart rate',
  'health.last_measured': 'Last measured',
  'health.source': 'Data source',
  'health.readings_count': 'Readings',
  'health.no_health_data': 'No health data yet',
  'health.no_health_data_message':
      'Log your first measurement to see your heart trends.',
  'health.add_measurement': 'Log measurement',
  'health.save_measurement': 'Save measurement',
  'health.measurement_saved': 'Measurement saved',
  'health.alerts': 'Health alerts',
  'health.no_health_alerts': 'No active alerts',
  'health.no_health_alerts_message': 'No patterns need attention yet.',
  'health.sleep_minutes_label': 'Sleep (minutes)',
  'health.and_heart': 'Health & heart',
  'health.heart_rate_detail': 'Heart rate detail',
  'health.stale_health_data': 'Data may be stale',
  'health.offline_cached_data': 'Showing saved data. Check your connection.',
  'health.pending_sync_writes.one': '{count} change waiting to sync.',
  'health.pending_sync_writes.other': '{count} changes waiting to sync.',
  'health.measurement_queued':
      'Measurement saved and will sync when you are online.',
  'health.changes_queued': 'Changes saved and will sync when you are online.',
  'health.view_heart_rate': 'View heart rate',
  'health.min_heart_rate_label': 'Minimum heart rate',
  'health.max_heart_rate_label': 'Maximum heart rate',
  'health.heart_rate_detail_value': 'resting {resting} bpm · max {max}',
  'health.source_manual': 'Manual entry',
  'health.source_sensor': 'Sensor',
  'health.source_wearable': 'Wearable',
  'health.source_gps': 'GPS',
  'health.source_activity_sync': 'Activity sync',
  'health.source_glucometer': 'Glucometer',
  'health.source_ecg': 'ECG',
  'health.source_lab': 'Lab result',
  'health.source_integration': 'Integration',
  'health.source_body_metrics': 'Body metrics',
  'health.source_activity': 'Activity',
  'health.sync_disabled': 'Health sync is temporarily disabled.',
};

extension HealthText on AppLocalizations {
  String get healthSummary => _text('health.summary', healthId, healthEn);
  String get restingHeartRate =>
      _text('health.resting_heart_rate', healthId, healthEn);
  String get lastMeasured => _text('health.last_measured', healthId, healthEn);
  String get healthSource => _text('health.source', healthId, healthEn);
  String get readingsCount =>
      _text('health.readings_count', healthId, healthEn);
  String get noHealthData => _text('health.no_health_data', healthId, healthEn);
  String get noHealthDataMessage =>
      _text('health.no_health_data_message', healthId, healthEn);
  String get addMeasurement =>
      _text('health.add_measurement', healthId, healthEn);
  String get saveMeasurement =>
      _text('health.save_measurement', healthId, healthEn);
  String get measurementSaved =>
      _text('health.measurement_saved', healthId, healthEn);
  String get healthAlerts => _text('health.alerts', healthId, healthEn);
  String get noHealthAlerts =>
      _text('health.no_health_alerts', healthId, healthEn);
  String get noHealthAlertsMessage =>
      _text('health.no_health_alerts_message', healthId, healthEn);
  String get sleepMinutesLabel =>
      _text('health.sleep_minutes_label', healthId, healthEn);
  String get healthAndHeart => _text('health.and_heart', healthId, healthEn);
  String get heartRateDetail =>
      _text('health.heart_rate_detail', healthId, healthEn);
  String get staleHealthData =>
      _text('health.stale_health_data', healthId, healthEn);
  String get offlineCachedData =>
      _text('health.offline_cached_data', healthId, healthEn);
  String pendingSyncWrites(int count) => _format(
    _text(
      'health.pending_sync_writes.${count == 1 ? 'one' : 'other'}',
      healthId,
      healthEn,
    ),
    {'count': '$count'},
  );
  String get measurementQueued =>
      _text('health.measurement_queued', healthId, healthEn);
  String get changesQueued =>
      _text('health.changes_queued', healthId, healthEn);
  String get viewHeartRate =>
      _text('health.view_heart_rate', healthId, healthEn);
  String get minHeartRateLabel =>
      _text('health.min_heart_rate_label', healthId, healthEn);
  String get maxHeartRateLabel =>
      _text('health.max_heart_rate_label', healthId, healthEn);
  String heartRateDetailValue(int? resting, int? max) => _format(
    _text('health.heart_rate_detail_value', healthId, healthEn),
    {'resting': '${resting ?? '-'}', 'max': '${max ?? '-'}'},
  );
  String get sourceManual => _text('health.source_manual', healthId, healthEn);
  String get sourceSensor => _text('health.source_sensor', healthId, healthEn);
  String get sourceWearable =>
      _text('health.source_wearable', healthId, healthEn);
  String get sourceGps => _text('health.source_gps', healthId, healthEn);
  String get sourceActivitySync =>
      _text('health.source_activity_sync', healthId, healthEn);
  String get sourceGlucometer =>
      _text('health.source_glucometer', healthId, healthEn);
  String get sourceEcg => _text('health.source_ecg', healthId, healthEn);
  String get sourceLab => _text('health.source_lab', healthId, healthEn);
  String get sourceIntegration =>
      _text('health.source_integration', healthId, healthEn);
  String get sourceBodyMetrics =>
      _text('health.source_body_metrics', healthId, healthEn);
  String get sourceActivity =>
      _text('health.source_activity', healthId, healthEn);
  String get healthSync => _text('health.sync_title', healthId, healthEn);
  String get healthSyncSubtitle =>
      _text('health.sync_subtitle', healthId, healthEn);
  String get healthSyncSourceNote =>
      _text('health.sync_source_note', healthId, healthEn);
  String get healthSyncConnect =>
      _text('health.sync_connect', healthId, healthEn);
  String get healthSyncRefresh =>
      _text('health.sync_refresh', healthId, healthEn);
  String get healthSyncConnected =>
      _text('health.sync_connected', healthId, healthEn);
  String get healthSyncUnavailable =>
      _text('health.sync_unavailable', healthId, healthEn);
  String get healthSyncFailed =>
      _text('health.sync_failed', healthId, healthEn);
  String get healthSyncSteps => _text('health.sync_steps', healthId, healthEn);
  String get healthSyncSend => _text('health.sync_send', healthId, healthEn);
  String get healthSyncSent => _text('health.sync_sent', healthId, healthEn);
  String get healthSyncSendFailed =>
      _text('health.sync_send_failed', healthId, healthEn);
  String get healthSyncEmpty => _text('health.sync_empty', healthId, healthEn);
  String get healthSyncDisabled =>
      _text('health.sync_disabled', healthId, healthEn);
  String get healthDataQualityTitle =>
      _text('health.data_quality_title', healthId, healthEn);
  String get healthDataQualityBody =>
      _text('health.data_quality_body', healthId, healthEn);
  String get healthModelVersion =>
      _text('health.model_version', healthId, healthEn);
  String get healthRuleVersion =>
      _text('health.rule_version', healthId, healthEn);
  String get healthRecordingTitle =>
      _text('health.recording_title', healthId, healthEn);
  String get healthRecordingBody =>
      _text('health.recording_body', healthId, healthEn);
}
