import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/health/models/health_model.dart';

void main() {
  test('parses heart-rate summary and safety alert', () {
    final summary = HealthSummaryModel.fromJson({
      'date': '2026-12-11',
      'restingHeartRate': 62,
      'averageHeartRate': 78,
      'minHeartRate': 48,
      'maxHeartRate': 154,
      'readingsCount': 42,
      'source': 'strava',
      'lastMeasuredAt': '2026-12-11T08:00:00Z',
      'alerts': [
        {
          'category': 'heart_rate',
          'severity': 'high',
          'title': 'Check your recovery',
          'message': 'Resting heart rate is elevated.',
          'recommendedAction': 'Rest and verify the sensor.',
          'disclaimer': 'Not a diagnosis.',
        },
      ],
    });

    expect(summary.restingHeartRate, 62);
    expect(summary.readingsCount, 42);
    expect(summary.alerts.single.severity, HealthAlertSeverity.high);
    expect(summary.alerts.single.recommendedAction, contains('Rest'));
  });

  test('returns safe defaults for missing health values', () {
    final summary = HealthSummaryModel.fromJson({'date': '2026-12-11'});

    expect(summary.restingHeartRate, isNull);
    expect(summary.alerts, isEmpty);
  });
}
