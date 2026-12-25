import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/data/services/health_api.dart';

void main() {
  test('getSummary parses backend health summary', () async {
    final api = HealthApi(
      client: MockClient((request) async {
        expect(request.url.path, '/api/health/summary');
        expect(request.headers['Authorization'], 'Bearer test-token');
        return http.Response(
          jsonEncode({
            'date': '2026-12-11',
            'restingHeartRate': 62,
            'averageHeartRate': 78,
            'readingsCount': 5,
            'source': 'manual',
            'alerts': <dynamic>[],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
      baseUrl: 'http://example.test',
      tokenProvider: () async => 'test-token',
    );

    final summary = await api.getSummary();

    expect(summary.restingHeartRate, 62);
    expect(summary.readingsCount, 5);
  });

  test(
    'postMeasurement sends measurements and parses returned alerts',
    () async {
      Map<String, dynamic> sentBody = {};
      final api = HealthApi(
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/health/measurements');
          sentBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'alerts': [
                {
                  'category': 'heart_rate',
                  'severity': 'high',
                  'title': 'Elevated resting heart rate',
                  'message': 'Readings are elevated.',
                  'recommendedAction': 'Rest.',
                  'disclaimer': 'Not a diagnosis.',
                },
              ],
            }),
            201,
            headers: {'content-type': 'application/json'},
          );
        }),
        baseUrl: 'http://example.test',
        tokenProvider: () async => 'test-token',
      );

      final alerts = await api.postMeasurement(
        measuredAt: DateTime.utc(2026, 12, 11, 8),
        restingHeartRate: 125,
      );

      expect(sentBody['restingHeartRate'], 125);
      expect(sentBody.containsKey('heartRate'), isFalse);
      expect(alerts.single.severity, HealthAlertSeverity.high);
    },
  );

  test('getAlerts parses alert list', () async {
    final api = HealthApi(
      client: MockClient((request) async {
        return http.Response(
          jsonEncode([
            {
              'category': 'symptoms',
              'severity': 'emergency',
              'title': 'Urgent symptoms reported',
              'message': 'Seek help.',
              'recommendedAction': 'Seek emergency medical help now.',
              'disclaimer': 'Not a diagnosis.',
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
      baseUrl: 'http://example.test',
      tokenProvider: () async => 'test-token',
    );

    final alerts = await api.getAlerts();

    expect(alerts.single.severity, HealthAlertSeverity.emergency);
  });
}
