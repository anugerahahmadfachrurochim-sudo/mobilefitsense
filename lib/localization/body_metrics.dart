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
}
