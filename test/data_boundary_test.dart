import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/models/sync_operation.dart';
import 'package:mobile/data/repositories/home_repository.dart';
import 'package:mobile/data/repositories/personalization_repository.dart';
import 'package:mobile/data/services/cache_service.dart';
import 'package:mobile/data/services/sync_service.dart';
import 'package:mobile/features/home/models/home_model.dart';
import 'package:mobile/features/personalization/models/profile_models.dart';
import 'package:mobile/utils/http/api_client.dart';
import 'package:mobile/utils/local_storage/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('home repository parses the canonical home response', () async {
    final repository = HomeRepository(
      apiClient: ApiClient(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          expect(request.url.path, '/api/home');
          return http.Response(
            jsonEncode({
              'date': '2026-12-11T10:00:00Z',
              'activeMinutes': 120,
              'caloriesBurned': 640,
              'completedWorkouts': 3,
              'activeDays': 3,
              'averageHeartRate': 78,
              'consistencyPercent': 43,
              'insights': <dynamic>[],
            }),
            200,
          );
        }),
      ),
    );

    final home = await repository.getHome();

    expect(home, isA<HomeModel>());
    expect(home.activeMinutes, 120);
    expect(home.consistencyPercent, 43);
  });

  test(
    'cache entries are isolated by user and expose stale metadata',
    () async {
      SharedPreferences.setMockInitialValues({});
      final cache = CacheService(storage: await LocalStorage.open());
      final savedAt = DateTime.utc(2026, 12, 11, 8);

      await cache.write(
        uid: 'uid-a',
        resource: 'home',
        data: {'activeMinutes': 10},
        savedAt: savedAt,
      );

      final current = await cache.read(uid: 'uid-a', resource: 'home');
      final otherUser = await cache.read(uid: 'uid-b', resource: 'home');

      expect(current?.data, {'activeMinutes': 10});
      expect(
        current?.isStale(
          const Duration(hours: 1),
          now: DateTime.utc(2026, 12, 11, 8, 30),
        ),
        isFalse,
      );
      expect(
        current?.isStale(
          const Duration(hours: 1),
          now: DateTime.utc(2026, 12, 11, 10),
        ),
        isTrue,
      );
      expect(otherUser, isNull);
    },
  );

  test('cache entries are separated by the active locale', () async {
    SharedPreferences.setMockInitialValues({});
    final cache = CacheService(storage: await LocalStorage.open());

    cache.localeProvider = () => 'id';
    await cache.write(
      uid: 'uid-a',
      resource: 'home',
      data: {'greeting': 'Halo'},
    );
    cache.localeProvider = () => 'en';
    await cache.write(
      uid: 'uid-a',
      resource: 'home',
      data: {'greeting': 'Hello'},
    );

    cache.localeProvider = () => 'id';
    expect(
      (await cache.read(uid: 'uid-a', resource: 'home'))?.data,
      {'greeting': 'Halo'},
    );
    cache.localeProvider = () => 'en';
    expect(
      (await cache.read(uid: 'uid-a', resource: 'home'))?.data,
      {'greeting': 'Hello'},
    );
  });

  test(
    'sync queue retains failed writes and replays them successfully',
    () async {
      SharedPreferences.setMockInitialValues({});
      final queue = SyncService(
        storage: await LocalStorage.open(),
        now: () => DateTime.utc(2026, 12, 11, 8),
      );
      await queue.enqueue(
        uid: 'uid-a',
        operation: 'activity.create',
        path: '/api/activity',
        body: {'title': 'Walk'},
        idempotencyKey: 'operation-1',
      );

      var attempts = 0;
      final firstFlush = await queue.flush(
        uid: 'uid-a',
        execute: (operation) async {
          attempts++;
          expect(operation.idempotencyKey, 'operation-1');
          throw StateError('offline');
        },
      );

      expect(firstFlush.failed, 1);
      expect((await queue.pending(uid: 'uid-a')).single.attempts, 1);

      final secondFlush = await queue.flush(
        uid: 'uid-a',
        execute: (operation) async {
          attempts++;
          expect(operation.body['title'], 'Walk');
        },
      );

      expect(secondFlush.completed, 1);
      expect(attempts, 2);
      expect(await queue.pending(uid: 'uid-a'), isEmpty);
    },
  );

  test('queued operation serialization preserves retry metadata', () {
    final operation = SyncOperation(
      id: 'queue-1',
      uid: 'uid-a',
      operation: 'workout.session.create',
      path: '/api/workouts/sessions',
      body: {'planId': 'plan-1'},
      idempotencyKey: 'operation-2',
      attempts: 2,
      createdAt: DateTime.utc(2026, 12, 11, 8),
      lastAttemptAt: DateTime.utc(2026, 12, 11, 8, 5),
    );

    final restored = SyncOperation.fromJson(operation.toJson());

    expect(restored.id, operation.id);
    expect(restored.body, operation.body);
    expect(restored.attempts, 2);
    expect(restored.lastAttemptAt, operation.lastAttemptAt);
  });

  test('profile writes send ISO calendar dates', () async {
    Map<String, dynamic> sentBody = {};
    final repository = PersonalizationRepository(
      apiClient: ApiClient(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          expect(request.method, 'PUT');
          expect(request.url.path, '/api/users/me');
          sentBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({'uid': 'uid-a'}), 200);
        }),
      ),
    );

    await repository.saveProfile(
      ProfileDraft(
        firstName: 'Fit',
        lastName: 'Sense',
        birthDate: DateTime(2000, 1, 2),
      ),
    );

    expect(sentBody['birthDate'], '2000-01-02');
  });
}
