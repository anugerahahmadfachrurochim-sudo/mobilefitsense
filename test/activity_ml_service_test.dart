import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/models/intelligence_result.dart';
import 'package:mobile/features/activity/models/activity_ml_models.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/activity/services/activity_ml_service.dart';

void main() {
  group('ActivityMlService observation', () {
    test('sends only measured session values', () {
      final session = LiveActivitySession(
        kind: ActivityKind.outdoorRunning,
        startedAt: DateTime.utc(2026, 1, 1),
        elapsed: const Duration(minutes: 12),
        distanceMeters: 2340,
        calories: 180.5,
      );

      final observation = ActivityMlService.observationFor(session);

      expect(observation['activity_kind'], 'outdoor_running');
      expect(observation['duration_minutes'], 12);
      expect(observation['distance_km'], 2.34);
      expect(observation['calories'], 180.5);
      expect(observation['source'], 'gps');
      expect(observation['observed_at'], isA<String>());
    });
  });

  group('ActivityMlPrediction', () {
    test('maps model predictions from the backend envelope', () {
      final prediction = ActivityMlPrediction.fromIntelligence(
        IntelligenceResult.fromJson({
          'status': 'ok',
          'confidence': 0.7,
          'dataQuality': 'high',
          'result': {
            'fitness': {'intensity': 'vigorous'},
          },
          'models': {
            'modelVersion': 'fitsense-ml-v3',
            'predictions': {
              'intensity': {'label': 'high'},
              'calories': {'value': 321.5},
              'fitness': {'value': 60.0},
            },
            'recommendations': [
              {'key': 'rec_hydrate', 'text': 'Jaga hidrasi.'},
            ],
          },
        }),
      );

      expect(prediction.intensity, 'high');
      expect(prediction.calories, 321.5);
      expect(prediction.performanceScore, 60.0);
      expect(prediction.recommendation, 'Jaga hidrasi.');
      expect(prediction.modelVersion, 'fitsense-ml-v3');
      expect(prediction.confidence, 0.7);
      expect(prediction.dataQuality, 'high');
    });

    test('falls back to the rules intensity when models are absent', () {
      final prediction = ActivityMlPrediction.fromIntelligence(
        IntelligenceResult.fromJson({
          'status': 'ok',
          'result': {
            'fitness': {'intensity': 'light'},
          },
        }),
      );

      expect(prediction.intensity, 'light');
      expect(prediction.calories, isNull);
      expect(prediction.performanceScore, isNull);
      expect(prediction.recommendation, isNull);
    });
  });
}
