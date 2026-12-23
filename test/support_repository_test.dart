import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/models/support_models.dart';
import 'package:mobile/data/repositories/support_repository.dart';
import 'package:mobile/utils/http/api_client.dart';

void main() {
  test('support repository posts the message to the backend', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({'id': 'support-1'}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final repository = SupportRepository(
      apiClient: ApiClient(baseUrl: 'http://localhost:8081', client: client),
    );

    await repository.submit(
      const SupportRequestInput(
        category: 'technical',
        subject: 'Crash',
        message: 'It closes after the splash screen.',
        platform: 'android',
        appVersion: '1.0.0',
      ),
    );

    expect(captured.method, 'POST');
    expect(captured.url.path, '/api/support');
    final body = jsonDecode(captured.body) as Map<String, dynamic>;
    expect(body['category'], 'technical');
    expect(body['subject'], 'Crash');
    expect(body['message'], 'It closes after the splash screen.');
    expect(body['platform'], 'android');
    expect(body['appVersion'], '1.0.0');
  });
}
