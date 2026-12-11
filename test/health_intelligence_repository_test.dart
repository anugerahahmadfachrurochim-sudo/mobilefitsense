import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/models/intelligence_result.dart';
import 'package:mobile/features/health_intelligence/models/health_intelligence_models.dart';

void main() {
  test('intelligence result preserves non-diagnostic limitation metadata', () {
    final result = IntelligenceResult.fromJson({
      'result': {'activityKind': 'running', 'intensity': 'vigorous'},
      'status': 'ok',
      'confidence': 0.55,
      'dataQuality': 'high',
      'sources': ['wearable'],
      'generatedAt': '2026-12-11T00:00:00Z',
      'ruleVersion': 'fitness-rules-v1',
      'limitationKeys': ['fitness_signal_not_medical_diagnosis'],
    });

    expect(result.result['activityKind'], 'running');
    expect(result.limitationKeys, ['fitness_signal_not_medical_diagnosis']);
    expect(result.ruleVersion, 'fitness-rules-v1');
  });

  test('health screening envelope parses assessment and safety metadata', () {
    final screening = HealthScreeningResult.fromJson({
      'result': {
        'bmi': 22.9,
        'bmiCategory': 'ideal',
        'idealWeight': {'minKg': 56.7, 'maxKg': 76.3},
        'heartRate': {'latestBpm': 78, 'restingBpm': 62, 'status': 'normal'},
        'bloodPressure': {
          'systolic': 185,
          'diastolic': 125,
          'category': 'crisis',
        },
        'recommendations': ['Segera cari bantuan medis.'],
      },
      'status': 'ok',
      'confidence': 0.8,
      'dataQuality': 'high',
      'sources': ['manual', 'body_metrics'],
      'generatedAt': '2026-12-11T00:00:00Z',
      'modelVersion': 'health-rules-v1',
      'ruleVersion': 'health-rules-v1',
      'limitationKeys': ['limitation_organ_systems_inferred'],
      'safetyFlagKeys': ['safety_urgent_consultation'],
    });

    expect(screening.assessment, isNotNull);
    expect(screening.assessment!.bmi, 22.9);
    expect(screening.assessment!.bloodPressure.value, 185);
    expect(screening.intelligence.dataQuality, 'high');
    expect(screening.intelligence.confidence, 0.8);
    expect(screening.intelligence.safetyFlagKeys, [
      'safety_urgent_consultation',
    ]);
  });

  test('malformed screening result stays safe instead of crashing', () {
    final screening = HealthScreeningResult.fromJson({
      'result': 'not-an-object',
      'status': 'invalid',
      'confidence': 7,
      'dataQuality': 'unknown',
    });

    expect(screening.assessment, isNull);
    expect(screening.intelligence.status, 'invalid');
    expect(screening.intelligence.confidence, 1.0);
    expect(screening.intelligence.dataQuality, 'unknown');
  });
}
