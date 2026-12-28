import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/repositories/activity_repository.dart';
import '../../../data/services/health_api.dart';
import '../../../data/services/wear_bridge_service.dart';
import '../../activity/models/activity_models.dart';

/// Persists workouts and heart-rate readings recorded directly on Wear OS
/// when the user is signed out or offline, then replays them with stable
/// idempotency keys once an account and connection are available.
class WearLocalStore {
  WearLocalStore({WearBridgeService? bridge})
    : _bridge = bridge ?? WearBridgeService();

  static const _queueKey = 'fitsense_wear_local_outbox';
  static const _lastBpmKey = 'fitsense_wear_last_bpm';
  static const _todayMinutesKey = 'fitsense_wear_today_minutes';
  static const _todayCaloriesKey = 'fitsense_wear_today_calories';
  static const _todayDateKey = 'fitsense_wear_today_date';

  final WearBridgeService _bridge;

  Future<List<Map<String, dynamic>>> pending() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_queueKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  Future<int> pendingCount() async => (await pending()).length;

  Future<void> saveHeartRate({
    required int bpm,
    required DateTime measuredAt,
    String? idempotencyKey,
    String ownerUid = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastBpmKey, bpm);
    final id = idempotencyKey ?? 'wear_hr_${measuredAt.microsecondsSinceEpoch}';
    final isoTime = measuredAt.toUtc().toIso8601String();
    final items = (await pending()).toList();
    items.add({
      'id': id,
      'type': 'heart_rate',
      'bpm': bpm,
      'measuredAt': isoTime,
    });
    await prefs.setString(_queueKey, jsonEncode(items));
    await _publishToPhone(
      id: id,
      type: 'heart_rate',
      ownerUid: ownerUid,
      payload: {
        'heartRate': bpm,
        'measuredAt': isoTime,
        'source': 'wearable',
      },
    );
  }

  Future<void> saveWorkout({
    required ActivityLogInput input,
    String? idempotencyKey,
    String ownerUid = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await _addDailyTotals(
      prefs,
      minutes: input.durationMinutes,
      calories: input.calories ?? 0,
    );
    if (input.averageHeartRate != null && input.averageHeartRate! > 0) {
      await prefs.setInt(_lastBpmKey, input.averageHeartRate!);
    }
    final id =
        idempotencyKey ?? 'wear_wo_${input.startedAt.microsecondsSinceEpoch}';
    final payload = input.toJson();
    final items = (await pending()).toList();
    items.add({
      'id': id,
      'type': 'workout',
      'payload': payload,
    });
    await prefs.setString(_queueKey, jsonEncode(items));
    await _publishToPhone(
      id: id,
      type: 'workout',
      ownerUid: ownerUid,
      payload: payload,
    );
  }

  /// Queues a body-health snapshot from the watch and publishes it to the
  /// paired phone over the Wear OS Data Layer outbox.
  Future<void> saveHealthSnapshot({
    required DateTime measuredAt,
    int? heartRate,
    double? weightKg,
    int? sleepMinutes,
    double? oxygenSaturation,
    int? steps,
    double? calories,
    double? distanceMeters,
    String? idempotencyKey,
    String ownerUid = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (heartRate != null && heartRate > 0) {
      await prefs.setInt(_lastBpmKey, heartRate);
    }
    final id = idempotencyKey ?? 'wear_hs_${measuredAt.microsecondsSinceEpoch}';
    final payload = <String, dynamic>{
      'measuredAt': measuredAt.toUtc().toIso8601String(),
      'heartRate': ?heartRate,
      'weightKg': ?weightKg,
      'sleepMinutes': ?sleepMinutes,
      'oxygenSaturation': ?oxygenSaturation,
      'steps': ?steps,
      'calories': ?calories,
      'distanceMeters': ?distanceMeters,
      'source': 'wearable',
    };
    final items = (await pending()).toList();
    items.add({
      'id': id,
      'type': 'health_snapshot',
      'payload': payload,
    });
    await prefs.setString(_queueKey, jsonEncode(items));
    await _publishToPhone(
      id: id,
      type: 'health_snapshot',
      ownerUid: ownerUid,
      payload: payload,
    );
  }

  Future<void> _publishToPhone({
    required String id,
    required String type,
    required String ownerUid,
    required Map<String, dynamic> payload,
  }) async {
    try {
      await _bridge.publish(
        '/fitsense/outbox/$id',
        jsonEncode({
          'id': id,
          'type': type,
          'ownerUid': ownerUid,
          'payload': payload,
        }),
      );
    } catch (_) {
      // Local queue already holds the record; Data Layer publish is best-effort.
    }
  }

  Future<void> recordLocalDailyTotals({
    required int minutes,
    required double calories,
    int? heartRate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await _addDailyTotals(prefs, minutes: minutes, calories: calories);
    if (heartRate != null && heartRate > 0) {
      await prefs.setInt(_lastBpmKey, heartRate);
    }
  }

  Future<void> recordLocalBpm(int bpm) async {
    if (bpm <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastBpmKey, bpm);
  }

  Future<WearLocalSummary> loadSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final storedDate = prefs.getString(_todayDateKey);
    final sameDay = storedDate == today;
    final items = await pending();
    return WearLocalSummary(
      activeMinutes: sameDay ? (prefs.getInt(_todayMinutesKey) ?? 0) : 0,
      caloriesBurned: sameDay ? (prefs.getDouble(_todayCaloriesKey) ?? 0) : 0,
      lastHeartRate: prefs.getInt(_lastBpmKey),
      pendingCount: items.length,
    );
  }

  /// Uploads queued local watch records to the backend when signed in.
  /// Returns the number of items successfully accepted (uploaded or queued).
  Future<int> flushToBackend({
    required ActivityRepository activityRepository,
    required HealthApi healthApi,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final items = await pending();
    if (items.isEmpty) return 0;

    final remaining = <Map<String, dynamic>>[];
    var synced = 0;
    for (final item in items) {
      final id = (item['id'] ?? '').toString();
      final type = (item['type'] ?? '').toString();
      try {
        if (type == 'heart_rate') {
          final bpm = (item['bpm'] as num?)?.toInt();
          final measuredAt = DateTime.tryParse(
            item['measuredAt']?.toString() ?? '',
          );
          if (bpm == null || bpm <= 0 || bpm > 300 || measuredAt == null) {
            continue;
          }
          await healthApi.submitMeasurement(
            measuredAt: measuredAt,
            heartRate: bpm,
            source: 'wearable',
            idempotencyKey: id.isEmpty ? null : id,
          );
          synced++;
        } else if (type == 'workout') {
          final payload = (item['payload'] as Map?)?.cast<String, dynamic>();
          if (payload == null) continue;
          final input = ActivityLogInput(
            kind: ActivityKind.fromApi(payload['kind']?.toString()),
            title: (payload['title'] ?? payload['kind'] ?? 'Workout')
                .toString(),
            startedAt:
                DateTime.tryParse(payload['startedAt']?.toString() ?? '') ??
                DateTime.now().toUtc(),
            durationMinutes: (payload['durationMinutes'] as num?)?.toInt() ?? 1,
            calories: (payload['calories'] as num?)?.toDouble(),
            averageHeartRate: (payload['averageHeartRate'] as num?)?.toInt(),
            distanceMeters: (payload['distanceMeters'] as num?)?.toDouble(),
            source: (payload['source'] ?? 'wearable').toString(),
          );
          await activityRepository.logActivity(
            input,
            idempotencyKey: id.isEmpty ? null : id,
          );
          synced++;
        } else if (type == 'health_snapshot') {
          final payload = (item['payload'] as Map?)?.cast<String, dynamic>();
          if (payload == null) continue;
          final measuredAt =
              DateTime.tryParse(payload['measuredAt']?.toString() ?? '') ??
              DateTime.now().toUtc();
          await healthApi.submitMeasurement(
            measuredAt: measuredAt,
            heartRate: (payload['heartRate'] as num?)?.toInt(),
            weightKg: (payload['weightKg'] as num?)?.toDouble(),
            sleepMinutes: (payload['sleepMinutes'] as num?)?.toInt(),
            oxygenSaturation: (payload['oxygenSaturation'] as num?)?.toDouble(),
            steps: (payload['steps'] as num?)?.toInt(),
            calories: (payload['calories'] as num?)?.toDouble(),
            distanceMeters: (payload['distanceMeters'] as num?)?.toDouble(),
            source: (payload['source'] ?? 'wearable').toString(),
            idempotencyKey: id.isEmpty ? null : id,
          );
          synced++;
        }
      } catch (_) {
        remaining.add(item);
      }
    }
    await prefs.setString(_queueKey, jsonEncode(remaining));
    return synced;
  }

  Future<void> _addDailyTotals(
    SharedPreferences prefs, {
    required int minutes,
    required double calories,
  }) async {
    final today = _todayKey();
    final sameDay = prefs.getString(_todayDateKey) == today;
    final currentMinutes = sameDay ? (prefs.getInt(_todayMinutesKey) ?? 0) : 0;
    final currentCalories = sameDay
        ? (prefs.getDouble(_todayCaloriesKey) ?? 0)
        : 0.0;
    await prefs.setString(_todayDateKey, today);
    await prefs.setInt(_todayMinutesKey, currentMinutes + minutes);
    await prefs.setDouble(_todayCaloriesKey, currentCalories + calories);
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

class WearLocalSummary {
  const WearLocalSummary({
    this.activeMinutes = 0,
    this.caloriesBurned = 0,
    this.lastHeartRate,
    this.pendingCount = 0,
  });

  final int activeMinutes;
  final double caloriesBurned;
  final int? lastHeartRate;
  final int pendingCount;
}
