import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/repositories/body_metrics_repository.dart';
import 'package:mobile/data/repositories/body_profile_repository.dart';
import 'package:mobile/data/repositories/goals_repository.dart';
import 'package:mobile/data/repositories/nutrition_repository.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';
import 'package:mobile/features/nutrition/models/nutrition_models.dart';
import 'package:mobile/features/goals/models/goal_models.dart';
import 'package:mobile/utils/http/api_client.dart';

ApiClient _client(
  Future<http.Response> Function(http.Request) handler, {
  Map<String, String>? captured,
  List<http.Request>? requests,
}) {
  return ApiClient(
    baseUrl: 'https://example.test',
    tokenProvider: () async => 'token-1',
    client: MockClient((request) async {
      requests?.add(request);
      if (captured != null) {
        captured['method'] = request.method;
        captured['path'] = request.url.path;
        captured['query'] = request.url.query;
        captured['body'] = request.body;
        captured['idempotency'] =
            request.headers['Idempotency-Key'] ??
            request.headers['idempotency-key'] ??
            '';
      }
      return handler(request);
    }),
  );
}

void main() {
  test('nutrition repository reads a date and posts an entry', () async {
    final captured = <String, String>{};
    final api = _client(
      (request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'date': '2026-12-11',
              'totals': {'calories': 350},
              'entries': [],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'id': 'meal-1',
            'mealType': 'breakfast',
            'name': 'Oatmeal',
            'calories': 350,
          }),
          200,
        );
      },
      captured: captured,
    );
    final repository = NutritionRepository(apiClient: api);

    final diary = await repository.getDiary(date: DateTime.utc(2026, 12, 11));
    expect(diary.date, '2026-12-11');
    expect(captured['query'], 'date=2026-12-11');

    final entry = await repository.addEntry(
      const NutritionEntryInput(name: 'Oatmeal', calories: 350),
    );
    expect(entry.name, 'Oatmeal');
    expect(captured['method'], 'POST');
    expect(captured['path'], '/api/nutrition');
    expect(captured['idempotency'], isNotEmpty);
  });

  test('body metrics repository lists and creates metrics', () async {
    final captured = <String, String>{};
    final api = _client(
      (request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'items': [
                {'id': 'm1', 'weightKg': 68.5},
              ],
            }),
            200,
          );
        }
        return http.Response(jsonEncode({'id': 'm2', 'weightKg': 69.0}), 200);
      },
      captured: captured,
    );
    final repository = BodyMetricsRepository(apiClient: api);

    final list = await repository.list();
    expect(list.single.weightKg, 68.5);

    final created = await repository.add(const BodyMetricInput(weightKg: 69));
    expect(created.weightKg, 69);
    expect(captured['path'], '/api/body-metrics');
  });

  test('body metrics repository updates a metric with PUT', () async {
    final captured = <String, String>{};
    final api = _client(
      (_) async => http.Response(
        jsonEncode({'id': 'm1', 'weightKg': 68.0}),
        200,
      ),
      captured: captured,
    );

    final updated = await BodyMetricsRepository(apiClient: api).update(
      'm1',
      const BodyMetricInput(weightKg: 68),
    );

    expect(updated.id, 'm1');
    expect(captured['method'], 'PUT');
    expect(captured['path'], '/api/body-metrics/m1');
    expect(captured['idempotency'], isNotEmpty);
  });

  test('body metrics repository deletes a metric with DELETE', () async {
    final captured = <String, String>{};
    final api = _client(
      (_) async => http.Response(
        jsonEncode({'id': 'm1', 'weightKg': 68.0}),
        200,
      ),
      captured: captured,
    );

    final deleted = await BodyMetricsRepository(apiClient: api).delete('m1');

    expect(deleted.id, 'm1');
    expect(captured['method'], 'DELETE');
    expect(captured['path'], '/api/body-metrics/m1');
    expect(captured['idempotency'], isNotEmpty);
  });

  test('body profile repository reads and saves one profile', () async {
    final captured = <String, String>{};
    final api = _client(
      (request) async => http.Response(
        jsonEncode({
          'gender': 'female',
          'birthDate': '1995-03-12',
          'heightCm': 165,
          'weightKg': 60,
          'waistCm': 72,
          'fitnessLevel': 'moderate',
          'handDominance': 'right',
          'exerciseTarget': 'improve_endurance',
          'bmi': 22.04,
        }),
        200,
      ),
      captured: captured,
    );
    final repository = BodyProfileRepository(apiClient: api);

    final profile = await repository.get();
    expect(profile?.fitnessLevel, 'moderate');

    final saved = await repository.save(
      const BodyProfileInput(
        gender: 'female',
        heightCm: 165,
        weightKg: 60,
        waistCm: 72,
        fitnessLevel: 'moderate',
        handDominance: 'right',
        exerciseTarget: 'improve_endurance',
      ),
    );
    expect(saved.bmi, closeTo(22.04, 0.01));
    expect(captured['method'], 'PUT');
    expect(captured['path'], '/api/body-profile');
    expect(jsonDecode(captured['body']!)['exerciseTarget'], 'improve_endurance');
  });

  test('goals repository saves through PUT', () async {
    final captured = <String, String>{};
    final api = _client(
      (_) async => http.Response('{}', 200),
      captured: captured,
    );

    await GoalsRepository(apiClient: api).saveGoals(
      const FitnessGoals(dailyCalorieTarget: 2200),
    );
    expect(captured['method'], 'PUT');
    expect(captured['path'], '/api/goals');
    final body = jsonDecode(captured['body']!) as Map<String, dynamic>;
    expect(body['dailyCalorieTarget'], 2200);
  });

}

