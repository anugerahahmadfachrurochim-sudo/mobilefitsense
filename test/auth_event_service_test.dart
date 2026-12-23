import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/services/auth_event_service.dart';
import 'package:mobile/utils/http/api_client.dart';

void main() {
  test('auth event service posts the event to the backend', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        '{}',
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final service = AuthEventService(
      apiClient: ApiClient(baseUrl: 'http://localhost:8081', client: client),
    );

    await service.signIn(email: 'user@example.com', displayName: 'User');

    expect(captured.method, 'POST');
    expect(captured.url.path, '/api/auth-events');
    final body = jsonDecode(captured.body) as Map<String, dynamic>;
    expect(body['event'], 'sign_in');
    expect(body['email'], 'user@example.com');
    expect(body['displayName'], 'User');
  });

  test('auth event failures are swallowed', () async {
    final client = MockClient((request) async => http.Response('nope', 500));
    final service = AuthEventService(
      apiClient: ApiClient(baseUrl: 'http://localhost:8081', client: client),
    );

    await expectLater(service.signOut(email: 'user@example.com'), completes);
  });
}
