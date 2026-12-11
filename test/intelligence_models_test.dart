import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/models/intelligence_result.dart';

void main() {
  test('malformed intelligence payload becomes safe invalid result', () {
    final result = IntelligenceResult.fromJson({
      'result': 'not-a-map',
      'confidence': 9,
      'sources': [1, 'wearable'],
      'observedAt': 'bad-date',
      'generatedAt': '2026-12-11T00:00:00Z',
    });

    expect(result.status, 'invalid');
    expect(result.result, isEmpty);
    expect(result.confidence, 1);
    expect(result.sources, ['wearable']);
    expect(result.observedAt, isNull);
  });
}
