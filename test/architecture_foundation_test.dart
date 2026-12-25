import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/models/api_failure.dart';
import 'package:mobile/data/models/async_state.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';
import 'package:mobile/utils/http/api_client.dart';
import 'package:mobile/utils/local_storage/local_storage.dart';
import 'package:mobile/utils/logging/app_logger.dart';
import 'package:mobile/utils/validators/app_validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('async state represents loading, success, and failure', () {
    expect(AsyncState<int>.idle().status, AsyncStatus.idle);
    expect(AsyncState<int>.loading().status, AsyncStatus.loading);
    expect(AsyncState.success(42).data, 42);
    expect(
      AsyncState<int>.failure(
        const ApiFailure(code: 'offline', message: 'Offline'),
      ).error?.code,
      'offline',
    );
  });

  test('validators reject invalid values and accept valid values', () {
    expect(AppValidators.required(''), isNotNull);
    expect(AppValidators.integer('abc', min: 1, max: 10), isNotNull);
    expect(AppValidators.integer('7', min: 1, max: 10), isNull);
    expect(AppValidators.decimal('72.5', min: 25, max: 350), isNull);
  });

  test('formatters produce stable user-facing values', () {
    final date = DateTime.utc(2026, 12, 11, 8, 5);
    expect(AppFormatters.date(date), '11/12/2026');
    expect(AppFormatters.duration(const Duration(minutes: 65)), '1h 5m');
    expect(AppFormatters.number(1234.5), '1,234.5');
  });

  test('logger redacts secrets before forwarding records', () {
    final records = <String>[];
    final logger = AppLogger(writer: records.add);

    logger.info('request', data: {'accessToken': 'secret', 'uid': 'uid-1'});

    expect(records.single, contains('[REDACTED]'));
    expect(records.single, isNot(contains('secret')));
    expect(records.single, contains('uid-1'));
  });

  test('api client attaches bearer token and decodes JSON', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      tokenProvider: () async => 'token-1',
      client: MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer token-1');
        expect(request.url.path, '/api/ping');
        return http.Response(jsonEncode({'status': 'ok'}), 200);
      }),
    );

    final result = await client.getJson('/api/ping');

    expect(result['status'], 'ok');
  });

  test('api client converts non-success responses to typed failures', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      tokenProvider: () async => null,
      client: MockClient(
        (_) async => http.Response(jsonEncode({'message': 'No access'}), 403),
      ),
    );

    expect(
      () => client.getJson('/api/private'),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.statusCode,
          'statusCode',
          403,
        ),
      ),
    );
  });

  test('api client sends JSON bodies through PUT', () async {
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.headers['Content-Type'], 'application/json');
        expect(jsonDecode(request.body), {'name': 'FitSense'});
        return http.Response('{}', 200);
      }),
    );

    await client.putJson('/api/users/me', body: {'name': 'FitSense'});
  });

  test('local storage persists typed values', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorage.open();

    await storage.setString('locale', 'id');
    await storage.setBool('onboarded', true);

    expect(storage.getString('locale'), 'id');
    expect(storage.getBool('onboarded'), isTrue);
  });
}
