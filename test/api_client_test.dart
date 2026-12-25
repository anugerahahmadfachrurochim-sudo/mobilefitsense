import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/models/api_failure.dart';
import 'package:mobile/utils/http/api_client.dart';

void main() {
  test('sends the active locale so API text is localized', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      localeProvider: () => 'en',
      client: MockClient((request) async {
        expect(request.headers['Accept-Language'], 'en');
        return http.Response(jsonEncode({'ok': true}), 200);
      }),
    );

    expect(await client.getJson('/api/health'), {'ok': true});
  });

  test(
    'getJson sends auth, request ID, and encoded query parameters',
    () async {
      final client = ApiClient(
        baseUrl: 'https://example.test/',
        tokenProvider: () async => 'token-1',
        requestIdProvider: () => 'req-client-1',
        client: MockClient((request) async {
          expect(
            request.url.toString(),
            'https://example.test/api/items?q=heart+rate&limit=2',
          );
          expect(request.headers['Authorization'], 'Bearer token-1');
          expect(request.headers['x-request-id'], 'req-client-1');
          return http.Response(jsonEncode({'items': []}), 200);
        }),
      );

      expect(
        await client.getJson(
          '/api/items',
          queryParameters: {'q': 'heart rate', 'limit': '2'},
        ),
        {'items': []},
      );
    },
  );

  test('getJsonList accepts bare arrays and items envelopes', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        return switch (request.url.path) {
          '/api/bare' => http.Response(
            jsonEncode([
              {'id': 'a'},
            ]),
            200,
          ),
          '/api/envelope' => http.Response(
            jsonEncode({
              'items': [
                {'id': 'b'},
              ],
            }),
            200,
          ),
          _ => http.Response('{}', 200),
        };
      }),
    );

    expect(await client.getJsonList('/api/bare'), [
      {'id': 'a'},
    ]);
    expect(await client.getJsonList('/api/envelope'), [
      {'id': 'b'},
    ]);

    final failure = await _captureFailure(
      () => client.getJsonList('/api/invalid'),
    );
    expect(failure.code, 'invalid_response');
  });

  test('maps nested API errors and response request IDs', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((_) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'VALIDATION_ERROR',
              'message': 'Height must be between 80 and 250 cm.',
              'field': 'heightCm',
              'requestId': 'req-server-1',
            },
          }),
          422,
          headers: {'x-request-id': 'req-server-1'},
        );
      }),
    );

    final failure = await _captureFailure(() => client.getJson('/api/profile'));

    expect(failure.code, 'VALIDATION_ERROR');
    expect(failure.message, 'Height must be between 80 and 250 cm.');
    expect(failure.field, 'heightCm');
    expect(failure.requestId, 'req-server-1');
    expect(failure.statusCode, 422);
  });

  test('marks expired authentication responses as unauthorized', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((_) async {
        return http.Response(
          jsonEncode({
            'error': {
              'code': 'UNAUTHENTICATED',
              'message': 'missing bearer token',
              'requestId': 'req-auth-1',
            },
          }),
          401,
          headers: {'x-request-id': 'req-auth-1'},
        );
      }),
    );

    final failure = await _captureFailure(() => client.getJson('/api/home'));

    expect(failure.isUnauthorized, isTrue);
    expect(failure.code, 'UNAUTHENTICATED');
    expect(failure.requestId, 'req-auth-1');
  });

  test('maps request timeouts to a retryable timeout failure', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      requestTimeout: const Duration(milliseconds: 1),
      maxGetRetries: 0,
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return http.Response('{}', 200);
      }),
    );

    final failure = await _captureFailure(() => client.getJson('/api/slow'));

    expect(failure.code, 'timeout');
    expect(failure.message, 'The request timed out.');
  });

  test('maps malformed successful JSON to an API failure', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((_) async {
        return http.Response(
          '[1, 2, 3]',
          200,
          headers: {'x-request-id': 'req-malformed-1'},
        );
      }),
    );

    final failure = await _captureFailure(
      () => client.getJson('/api/malformed'),
    );

    expect(failure.code, 'invalid_response');
    expect(failure.requestId, 'req-malformed-1');
  });

  test('retries safe GET requests but never retries POST requests', () async {
    var getAttempts = 0;
    final getClient = ApiClient(
      baseUrl: 'https://example.test',
      maxGetRetries: 1,
      retryDelay: Duration.zero,
      client: MockClient((_) async {
        getAttempts++;
        if (getAttempts == 1) throw http.ClientException('offline');
        return http.Response(jsonEncode({'ok': true}), 200);
      }),
    );

    expect(await getClient.getJson('/api/retry'), {'ok': true});
    expect(getAttempts, 2);

    var postAttempts = 0;
    final postClient = ApiClient(
      baseUrl: 'https://example.test',
      maxGetRetries: 3,
      retryDelay: Duration.zero,
      client: MockClient((_) async {
        postAttempts++;
        throw http.ClientException('offline');
      }),
    );

    final failure = await _captureFailure(
      () => postClient.postJson('/api/write', body: {'value': 1}),
    );

    expect(failure.code, 'network_error');
    expect(postAttempts, 1);
  });
}

Future<ApiFailure> _captureFailure(Future<Object?> Function() operation) async {
  try {
    await operation();
    fail('Expected operation to throw ApiFailure.');
  } on ApiFailure catch (failure) {
    return failure;
  }
}
