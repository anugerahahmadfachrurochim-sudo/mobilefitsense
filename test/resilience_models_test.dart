import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/home/models/home_model.dart';

void main() {
  test('health summary does not crash on malformed date payloads', () {
    final summary = HealthSummaryModel.fromJson({
      'date': null,
      'readingsCount': 0,
      'alerts': <Object?>[null, 'invalid', <String, dynamic>{}],
    });

    expect(summary.readingsCount, 0);
    expect(summary.alerts, hasLength(1));
  });

  test('home model does not crash on malformed date payloads', () {
    final home = HomeModel.fromJson({
      'date': 42,
      'insights': <Object?>[null, 'invalid', <String, dynamic>{}],
    });

    expect(home.activeMinutes, 0);
    expect(home.insights, isNotEmpty);
  });
}
