import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/repositories/health_intelligence_repository.dart';
import 'package:mobile/utils/http/api_client.dart';

void main() {
  test(
    'analyzeObservation posts the observation and locale to Spring',
    () async {
      final repository = HealthIntelligenceRepository(
        apiClient: ApiClient(
          baseUrl: 'https://example.test',
          client: MockClient((request) async {
            expect(request.method, 'POST');
            expect(request.url.path, '/api/intelligence/analyze');
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body['locale'], 'en');
            expect(body['observation'], {'height_cm': 175});
            return http.Response(
              jsonEncode({
                'result': {
                  'health': {'bmi': 22.9},
                },
                'status': 'ok',
                'confidence': 0.6,
                'dataQuality': 'medium',
                'sources': ['manual'],
                'generatedAt': '2026-12-14T00:00:00Z',
                'ruleVersion': 'intelligence-service-v1',
                'limitationKeys': <String>[],
                'safetyFlagKeys': <String>[],
              }),
              200,
            );
          }),
        ),
      );

      final result = await repository.analyzeObservation(
        observation: {'height_cm': 175},
        locale: 'en',
      );

      expect(result.status, 'ok');
      expect(result.ruleVersion, 'intelligence-service-v1');
      expect(result.result['health'], {'bmi': 22.9});
    },
  );
}
