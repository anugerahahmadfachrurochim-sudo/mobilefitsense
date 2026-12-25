import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/repositories/motion_prediction_repository.dart';
import 'package:mobile/utils/http/api_client.dart';

void main() {
  test('sends a motion window to the backend fallback endpoint', () async {
    final apiClient = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        expect(request.url.path, '/api/activity/fallback-prediction');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['windowId'], 'window-1');
        expect((body['samples'] as List).length, 1);
        return http.Response(
          jsonEncode({
            'windowId': 'window-1',
            'activity': 'walking',
            'confidence': 0.9,
            'source': 'backend_fallback',
          }),
          200,
        );
      }),
    );

    final result = await MotionPredictionRepository(apiClient: apiClient)
        .predictFallback(
          windowId: 'window-1',
          samples: [
            {
              'accelerometerX': 1.0,
              'accelerometerY': 2.0,
              'accelerometerZ': 3.0,
              'gyroscopeX': 0.1,
              'gyroscopeY': 0.2,
              'gyroscopeZ': 0.3,
            },
          ],
        );

    expect(result['activity'], 'walking');
  });
}
