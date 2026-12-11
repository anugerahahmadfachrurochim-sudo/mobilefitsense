import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/models/intelligence_result.dart';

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
}
