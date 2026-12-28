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
        );
        await activityRepository.logActivity(input, idempotencyKey: record.id);
        await bridge.ack(record.uri);
        synced++;
      } else if (record.type == 'heart_rate') {
        await apiClient.postJson(
          '/api/health/measurements',
          body: {
            'measuredAt': record.payload['measuredAt'],
            'heartRate': record.payload['heartRate'],
            'source': record.payload['source'] ?? 'wearable',
          },
          idempotencyKey: record.id,
        );
        await bridge.ack(record.uri);
        synced++;
      }
    }
    return synced;
  }

  Future<void> publishSession({required String ownerUid, String? language}) async {
    await bridge.publish(
      '/fitsense/state/session',
      jsonEncode({'ownerUid': ownerUid, 'language': language}),
    );
  }

  Future<void> publishSummary(Map<String, dynamic> summary) async {
    await bridge.publish('/fitsense/state/summary', jsonEncode(summary));
  }
}
