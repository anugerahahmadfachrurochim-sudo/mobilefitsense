import 'dart:convert';

import '../../features/activity/models/activity_models.dart';
import '../../utils/http/api_client.dart';
import '../models/wear_record.dart';
import '../services/wear_bridge_service.dart';
import 'activity_repository.dart';

class WearSyncRepository {
  WearSyncRepository({
    required this.bridge,
    required this.activityRepository,
    required this.apiClient,
  });

  final WearBridgeService bridge;
  final ActivityRepository activityRepository;
  final ApiClient apiClient;

  Future<int> syncPending({required String ownerUid}) async {
    final items = await bridge.pending();
    var synced = 0;
    for (final item in items) {
      final record = WearRecord.fromBridgeItem(item);
      if (record.id.isEmpty || record.uri.isEmpty) continue;
      if (ownerUid.isNotEmpty && record.ownerUid.isNotEmpty && record.ownerUid != ownerUid) {
        continue;
      }
      if (record.type == 'workout') {
        final input = ActivityLogInput(
          kind: ActivityKind.fromApi(record.payload['kind']?.toString() ?? 'other'),
          title: (record.payload['title'] ?? record.payload['kind'] ?? 'Workout').toString(),
          startedAt: DateTime.tryParse(record.payload['startedAt']?.toString() ?? '') ?? DateTime.now().toUtc(),
          durationMinutes: (record.payload['durationMinutes'] as num?)?.toInt() ?? 1,
          calories: (record.payload['calories'] as num?)?.toDouble(),
          averageHeartRate: (record.payload['averageHeartRate'] as num?)?.toInt(),
          distanceMeters: (record.payload['distanceMeters'] as num?)?.toDouble(),
          source: (record.payload['source'] ?? 'wearable').toString(),
        );
        await activityRepository.logActivity(input, idempotencyKey: record.id);
        await bridge.ack(record.uri);
        synced++;
      } else if (record.type == 'heart_rate' ||
          record.type == 'health_snapshot') {
        final body = <String, dynamic>{
          'measuredAt':
              record.payload['measuredAt'] ??
              DateTime.now().toUtc().toIso8601String(),
          'source': record.payload['source'] ?? 'wearable',
        };
        for (final key in const [
          'heartRate',
          'restingHeartRate',
          'weightKg',
          'sleepMinutes',
          'oxygenSaturation',
          'steps',
          'calories',
          'distanceMeters',
        ]) {
          final value = record.payload[key];
          if (value != null) body[key] = value;
        }
        await apiClient.postJson(
          '/api/health/measurements',
          body: body,
          idempotencyKey: record.id,
        );
        await bridge.ack(record.uri);
        synced++;
      }
    }
    return synced;
  }

  Future<void> publishSession({
    required String ownerUid,
    String? language,
    String? email,
    String? displayName,
  }) async {
    await bridge.publish(
      '/fitsense/state/session',
      jsonEncode({
        'ownerUid': ownerUid,
        'language': language,
        if (email != null && email.isNotEmpty) 'email': email,
        if (displayName != null && displayName.isNotEmpty)
          'displayName': displayName,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  Future<void> publishSummary(Map<String, dynamic> summary) async {
    await bridge.publish('/fitsense/state/summary', jsonEncode(summary));
  }

  /// Reads the latest daily summary published by the paired phone over the
  /// Wear OS Data Layer (returns `null` when unavailable or not yet synced).
  Future<Map<String, dynamic>?> readSummary() async {
    final raw = await bridge.getState('/fitsense/state/summary');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } on FormatException {
      return null;
    }
  }

  /// Reads the latest session/language metadata published by the paired phone.
  Future<Map<String, dynamic>?> readSession() async {
    final raw = await bridge.getState('/fitsense/state/session');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } on FormatException {
      return null;
    }
  }
}
