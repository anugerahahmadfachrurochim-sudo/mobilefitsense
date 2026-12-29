import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/repositories/activity_repository.dart';
import '../../../data/services/health_api.dart';
import '../../../data/services/wear_bridge_service.dart';
import '../../activity/models/activity_models.dart';

/// Persisted account link obtained by exchanging a 6-digit pairing code from
/// the paired phone (or synced over Wear OS Data Layer). The `deviceToken`
/// authenticates the watch against the backend as the phone's exact verified
/// Google/Firebase account.
class LinkedWearAccount {
  const LinkedWearAccount({
    required this.deviceId,
    required this.deviceToken,
    required this.uid,
    this.email = '',
    this.displayName = '',
    this.linkedAt,
  });

  final String deviceId;
  final String deviceToken;
  final String uid;
  final String email;
  final String displayName;
  final DateTime? linkedAt;

  String get label =>
      email.isNotEmpty ? email : (displayName.isNotEmpty ? displayName : uid);

  Map<String, dynamic> toJson() => {
    'deviceId': deviceId,
    'deviceToken': deviceToken,
    'uid': uid,
    'email': email,
    'displayName': displayName,
    if (linkedAt != null) 'linkedAt': linkedAt!.toUtc().toIso8601String(),
  };

  factory LinkedWearAccount.fromJson(Map<String, dynamic> json) =>
      LinkedWearAccount(
        deviceId: (json['deviceId'] ?? '').toString(),
        deviceToken: (json['deviceToken'] ?? '').toString(),
        uid: (json['uid'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
        displayName: (json['displayName'] ?? '').toString(),
        linkedAt: DateTime.tryParse(json['linkedAt']?.toString() ?? ''),
      );

  bool get isValid => deviceToken.isNotEmpty && uid.isNotEmpty;
}

/// Persists workouts, heart-rate readings, platform snapshots, and the linked
/// Firebase account token recorded directly on Wear OS.
class WearLocalStore {
  WearLocalStore({WearBridgeService? bridge})
    : _bridge = bridge ?? WearBridgeService();

  static const _queueKey = 'fitsense_wear_local_outbox';
  static const _lastBpmKey = 'fitsense_wear_last_bpm';
  static const _todayMinutesKey = 'fitsense_wear_today_minutes';
  static const _todayCaloriesKey = 'fitsense_wear_today_calories';
  static const _todayDateKey = 'fitsense_wear_today_date';
  static const _snapshotKey = 'fitsense_wear_platform_snapshot';
  static const _linkedAccountKey = 'fitsense_wear_linked_account';

  final WearBridgeService _bridge;

  Future<LinkedWearAccount?> loadLinkedAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_linkedAccountKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final account = LinkedWearAccount.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      return account.isValid ? account : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> saveLinkedAccount(LinkedWearAccount account) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_linkedAccountKey, jsonEncode(account.toJson()));
  }

  Future<void> clearLinkedAccount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_linkedAccountKey);
  }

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

  /// Persists today's platform health summary (Health Connect / Apple Health)
  /// so the watch and the phone dashboard keep showing steps, sleep, distance
  /// and SpO2 even while the platform store is slow or offline.
  Future<void> savePlatformSnapshot({
    int? steps,
    int? sleepMinutes,
    double? distanceMeters,
    double? oxygenSaturation,
    double? calories,
    int? heartRate,
    double? weightKg,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = <String, dynamic>{
      'date': _todayKey(),
      'savedAt': DateTime.now().toUtc().toIso8601String(),
      'steps': ?steps,
      'sleepMinutes': ?sleepMinutes,
      'distanceMeters': ?distanceMeters,
      'oxygenSaturation': ?oxygenSaturation,
      'calories': ?calories,
      'heartRate': ?heartRate,
      'weightKg': ?weightKg,
    };
    await prefs.setString(_snapshotKey, jsonEncode(payload));
  }

  Future<WearLocalSummary> loadSummary() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayKey();
    final storedDate = prefs.getString(_todayDateKey);
    final sameDay = storedDate == today;
    final items = await pending();
    final snapshot = _readPlatformSnapshot(prefs, today);
    return WearLocalSummary(
      activeMinutes: sameDay ? (prefs.getInt(_todayMinutesKey) ?? 0) : 0,
      caloriesBurned: sameDay ? (prefs.getDouble(_todayCaloriesKey) ?? 0) : 0,
      lastHeartRate: prefs.getInt(_lastBpmKey),
      pendingCount: items.length,
      steps: snapshot.steps,
      sleepMinutes: snapshot.sleepMinutes,
      distanceMeters: snapshot.distanceMeters,
      oxygenSaturation: snapshot.oxygenSaturation,
      platformCalories: snapshot.calories,
      platformHeartRate: snapshot.heartRate,
      weightKg: snapshot.weightKg,
      snapshotSavedAt: snapshot.savedAt,
    );
  }

  _PlatformSnapshot _readPlatformSnapshot(
    SharedPreferences prefs,
    String today,
  ) {
    final raw = prefs.getString(_snapshotKey);
    if (raw == null || raw.isEmpty) return const _PlatformSnapshot();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const _PlatformSnapshot();
      if (decoded['date']?.toString() != today) {
        return const _PlatformSnapshot();
      }
      return _PlatformSnapshot(
        steps: (decoded['steps'] as num?)?.toInt() ?? 0,
        sleepMinutes: (decoded['sleepMinutes'] as num?)?.toInt() ?? 0,
        distanceMeters: (decoded['distanceMeters'] as num?)?.toDouble() ?? 0,
        oxygenSaturation: (decoded['oxygenSaturation'] as num?)?.toDouble(),
        calories: (decoded['calories'] as num?)?.toDouble() ?? 0,
        heartRate: (decoded['heartRate'] as num?)?.toInt(),
        weightKg: (decoded['weightKg'] as num?)?.toDouble(),
        savedAt: DateTime.tryParse(decoded['savedAt']?.toString() ?? ''),
      );
    } on FormatException {
      return const _PlatformSnapshot();
    }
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
    this.steps = 0,
    this.sleepMinutes = 0,
    this.distanceMeters = 0,
    this.oxygenSaturation,
    this.platformCalories = 0,
    this.platformHeartRate,
    this.weightKg,
    this.snapshotSavedAt,
  });

  final int activeMinutes;
  final double caloriesBurned;
  final int? lastHeartRate;
  final int pendingCount;

  /// Fields from today's persisted platform-health snapshot, if any.
  final int steps;
  final int sleepMinutes;
  final double distanceMeters;
  final double? oxygenSaturation;
  final double platformCalories;
  final int? platformHeartRate;
  final double? weightKg;
  final DateTime? snapshotSavedAt;

  bool get hasPlatformSnapshot =>
      steps > 0 ||
      sleepMinutes > 0 ||
      distanceMeters > 0 ||
      oxygenSaturation != null ||
      platformCalories > 0 ||
      platformHeartRate != null ||
      weightKg != null;
}

class _PlatformSnapshot {
  const _PlatformSnapshot({
    this.steps = 0,
    this.sleepMinutes = 0,
    this.distanceMeters = 0,
    this.oxygenSaturation,
    this.calories = 0,
    this.heartRate,
    this.weightKg,
    this.savedAt,
  });

  final int steps;
  final int sleepMinutes;
  final double distanceMeters;
  final double? oxygenSaturation;
  final double calories;
  final int? heartRate;
  final double? weightKg;
  final DateTime? savedAt;
}
