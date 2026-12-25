part of 'app_localizations.dart';

// Body Metrics text.

const Map<String, String> bodyMetricsId = {
  'body_metrics.no_body_metrics': 'Belum ada data tubuh',
  'body_metrics.no_body_metrics_message':
      'Catat berat, lemak tubuh, massa otot, atau lingkar pinggang.',
  'body_metrics.log_body_metric': 'Catat data tubuh',
  'body_metrics.weight_kg': 'Berat (kg)',
  'body_metrics.body_fat_percent': 'Lemak tubuh (%)',
  'body_metrics.muscle_mass_kg': 'Massa otot (kg)',
  'body_metrics.waist_cm': 'Lingkar pinggang (cm)',
  'body_metrics.edit': 'Edit data tubuh',
  'body_metrics.delete_confirm': 'Hapus data tubuh ini? Tindakan ini tidak bisa dibatalkan.',
  'body_metrics.saved': 'Data tubuh tersimpan.',
  'body_metrics.updated': 'Data tubuh diperbarui.',
  'body_metrics.deleted': 'Data tubuh dihapus.',
  'body_metrics.save_failed': 'Gagal menyimpan data tubuh.',
  'body_metrics.update_failed': 'Gagal memperbarui data tubuh.',
  'body_metrics.delete_failed': 'Gagal menghapus data tubuh.',
  'body_metrics.validation_required': 'Isi minimal satu data tubuh.',
  'body_metrics.validation_weight': 'Berat harus antara 20–300 kg.',
  'body_metrics.validation_fat': 'Lemak tubuh harus antara 1–70%.',
  'body_metrics.validation_muscle': 'Massa otot harus antara 5–150 kg.',
  'body_metrics.validation_waist': 'Lingkar pinggang harus antara 30–250 cm.',
  'body_metrics.measured_at': 'Waktu pengukuran',
  'body_metrics.summary': 'Ringkasan terbaru',
  'body_metrics.latest_weight': 'Berat terbaru',
  'body_metrics.latest_fat': 'Lemak terbaru',
  'body_metrics.latest_muscle': 'Otot terbaru',
  'body_metrics.latest_waist': 'Pinggang terbaru',
  'body_metrics.history': 'Riwayat pengukuran',
};

const Map<String, String> bodyMetricsEn = {
  'body_metrics.no_body_metrics': 'No body data yet',
  'body_metrics.no_body_metrics_message':
      'Log weight, body fat, muscle mass, or waist.',
  'body_metrics.log_body_metric': 'Log body metric',
  'body_metrics.weight_kg': 'Weight (kg)',
  'body_metrics.body_fat_percent': 'Body fat (%)',
  'body_metrics.muscle_mass_kg': 'Muscle mass (kg)',
  'body_metrics.waist_cm': 'Waist (cm)',
  'body_metrics.edit': 'Edit body data',
  'body_metrics.delete_confirm': 'Delete this body data? This cannot be undone.',
  'body_metrics.saved': 'Body data saved.',
  'body_metrics.updated': 'Body data updated.',
  'body_metrics.deleted': 'Body data deleted.',
  'body_metrics.save_failed': 'Failed to save body data.',
  'body_metrics.update_failed': 'Failed to update body data.',
  'body_metrics.delete_failed': 'Failed to delete body data.',
  'body_metrics.validation_required': 'Enter at least one body metric.',
  'body_metrics.validation_weight': 'Weight must be between 20–300 kg.',
  'body_metrics.validation_fat': 'Body fat must be between 1–70%.',
  'body_metrics.validation_muscle': 'Muscle mass must be between 5–150 kg.',
  'body_metrics.validation_waist': 'Waist must be between 30–250 cm.',
  'body_metrics.measured_at': 'Measurement time',
  'body_metrics.summary': 'Latest summary',
  'body_metrics.latest_weight': 'Latest weight',
  'body_metrics.latest_fat': 'Latest body fat',
  'body_metrics.latest_muscle': 'Latest muscle',
  'body_metrics.latest_waist': 'Latest waist',
  'body_metrics.history': 'Measurement history',
};

extension BodyMetricsText on AppLocalizations {
  String get noBodyMetrics =>
      _text('body_metrics.no_body_metrics', bodyMetricsId, bodyMetricsEn);
  String get noBodyMetricsMessage => _text(
    'body_metrics.no_body_metrics_message',
    bodyMetricsId,
    bodyMetricsEn,
  );
  String get logBodyMetric =>
      _text('body_metrics.log_body_metric', bodyMetricsId, bodyMetricsEn);
  String get weightKg =>
      _text('body_metrics.weight_kg', bodyMetricsId, bodyMetricsEn);
  String get bodyFatPercent =>
      _text('body_metrics.body_fat_percent', bodyMetricsId, bodyMetricsEn);
  String get muscleMassKg =>
      _text('body_metrics.muscle_mass_kg', bodyMetricsId, bodyMetricsEn);
  String get waistCm =>
      _text('body_metrics.waist_cm', bodyMetricsId, bodyMetricsEn);
  String get editBodyMetric =>
      _text('body_metrics.edit', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricDeleteConfirm =>
      _text('body_metrics.delete_confirm', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricSaved =>
      _text('body_metrics.saved', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricUpdated =>
      _text('body_metrics.updated', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricDeleted =>
      _text('body_metrics.deleted', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricSaveFailed =>
      _text('body_metrics.save_failed', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricUpdateFailed =>
      _text('body_metrics.update_failed', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricDeleteFailed =>
      _text('body_metrics.delete_failed', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricValidationRequired =>
      _text('body_metrics.validation_required', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricValidationWeight =>
      _text('body_metrics.validation_weight', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricValidationFat =>
      _text('body_metrics.validation_fat', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricValidationMuscle =>
      _text('body_metrics.validation_muscle', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricValidationWaist =>
      _text('body_metrics.validation_waist', bodyMetricsId, bodyMetricsEn);
  String get measuredAt =>
      _text('body_metrics.measured_at', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricSummary =>
      _text('body_metrics.summary', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricLatestWeight =>
      _text('body_metrics.latest_weight', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricLatestFat =>
      _text('body_metrics.latest_fat', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricLatestMuscle =>
      _text('body_metrics.latest_muscle', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricLatestWaist =>
      _text('body_metrics.latest_waist', bodyMetricsId, bodyMetricsEn);
  String get bodyMetricHistory =>
      _text('body_metrics.history', bodyMetricsId, bodyMetricsEn);
}
