import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/activity/models/activity_models.dart';
import '../../features/wear/services/wear_local_store.dart';
import '../../utils/http/api_client.dart';
import '../models/wear_record.dart';
import '../services/wear_bridge_service.dart';
import 'activity_repository.dart';
import 'wear_link_repository.dart';

class WearSyncRepository {
  WearSyncRepository({
    required this.bridge,
    required this.activityRepository,
    required this.apiClient,
    WearLinkRepository? linkRepository,
  }) : _linkRepository = linkRepository ?? WearLinkRepository(apiClient: apiClient);

  static const _cachedProvisionKey = 'fitsense_phone_wear_provisioned_token';

  final WearBridgeService bridge;
  final ActivityRepository activityRepository;
  final ApiClient apiClient;
  final WearLinkRepository _linkRepository;

  Future<int> syncPending({required String ownerUid}) async {
    final items = await bridge.pending();
    var synced = 0;
    for (final item in items) {
      final record = WearRecord.fromBridgeItem(item);
      if (record.id.isEmpty || record.uri.isEmpty) continue;
      if (ownerUid.isNotEmpty &&
          record.ownerUid.isNotEmpty &&
          record.ownerUid != ownerUid) {
        continue;
      }
      if (record.type == 'workout') {
        final input = ActivityLogInput(
          kind: ActivityKind.fromApi(
            record.payload['kind']?.toString() ?? 'other',
          ),
          title: (record.payload['title'] ?? record.payload['kind'] ?? 'Workout')
              .toString(),
          startedAt:
              DateTime.tryParse(record.payload['startedAt']?.toString() ?? '') ??
              DateTime.now().toUtc(),
          durationMinutes:
              (record.payload['durationMinutes'] as num?)?.toInt() ?? 1,
          calories: (record.payload['calories'] as num?)?.toDouble(),
          averageHeartRate:
              (record.payload['averageHeartRate'] as num?)?.toInt(),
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

  /// Provisions (or reuses the cached) revocable Wear OS device token for the
  /// signed-in phone user so it can be sent automatically over Bluetooth /
  /// Wi-Fi Data Layer without requiring the user to type a pairing code.
  Future<LinkedWearAccount?> ensureProvisionedToken({
    required String ownerUid,
    String? email,
    String? displayName,
    String deviceName = 'Wear OS',
  }) async {
    if (ownerUid.isEmpty) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cachedProvisionKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final cached = LinkedWearAccount.fromJson(
            Map<String, dynamic>.from(decoded),
          );
          if (cached.isValid && cached.uid == ownerUid) {
            return cached;
          }
        }
      }
      final pairing = await _linkRepository.createPairingCode(
        displayName: displayName ?? email ?? '',
      );
      if (pairing.code.isEmpty) return null;
      final provisioned = await _linkRepository.exchangePairingCode(
        code: pairing.code,
        deviceName: deviceName,
      );
      if (!provisioned.isValid) return null;
      await prefs.setString(
        _cachedProvisionKey,
        jsonEncode(provisioned.toJson()),
      );
      return provisioned;
    } catch (_) {
      // Backend might be offline or migrating; session metadata still syncs.
      return null;
    }
  }

  Future<void> clearProvisionedToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cachedProvisionKey);
    } catch (_) {
      // Ignore storage errors.
    }
  }

  Future<void> publishSession({
    required String ownerUid,
    String? language,
    String? email,
    String? displayName,
    String? deviceId,
    String? deviceToken,
  }) async {
    await bridge.publish(
      '/fitsense/state/session',
      jsonEncode({
        'ownerUid': ownerUid,
        'language': language,
        if (email != null && email.isNotEmpty) 'email': email,
        if (displayName != null && displayName.isNotEmpty)
          'displayName': displayName,
        if (deviceId != null && deviceId.isNotEmpty) 'deviceId': deviceId,
        if (deviceToken != null && deviceToken.isNotEmpty)
          'deviceToken': deviceToken,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      }),
    );
  }

  /// Sends the phone's verified Google/Firebase account (and a scoped device
  /// token whenever the backend is reachable) straight to connected Wear OS
  /// watches over Bluetooth / Wi-Fi Data Layer.
  Future<bool> pushAccountOverWearLayer({
    required String ownerUid,
    String? language,
    String? email,
    String? displayName,
  }) async {
    final nodes = await connectedDeviceNames();
    final deviceName = nodes.isNotEmpty ? nodes.first : 'Wear OS';
    final provisioned = nodes.isNotEmpty
        ? await ensureProvisionedToken(
            ownerUid: ownerUid,
            email: email,
            displayName: displayName,
            deviceName: deviceName,
          )
        : null;
    await publishSession(
      ownerUid: ownerUid,
      language: language,
      email: email,
      displayName: displayName,
      deviceId: provisioned?.deviceId,
      deviceToken: provisioned?.deviceToken,
    );
    return provisioned != null;
  }

  /// Tells connected Wear OS watches that the phone signed out.
  Future<void> publishUnlink() async {
    await clearProvisionedToken();
    await bridge.publish(
      '/fitsense/state/unlink',
      jsonEncode({'unlinkedAt': DateTime.now().toUtc().toIso8601String()}),
    );
  }

  /// Asks the paired phone over Bluetooth / Wi-Fi to push its current
  /// Google/Firebase session and daily summary immediately.
  Future<int> requestSession() async {
    final payload = jsonEncode({
      'requestedAt': DateTime.now().toUtc().toIso8601String(),
    });
    final count = await bridge.sendMessage('/fitsense/request/session', payload);
    await bridge.publish('/fitsense/request/session', payload);
    return count;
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

  /// Returns display names of paired Wear OS watches / phones currently
  /// connected via Google Play Services Wearable (Bluetooth / Wi-Fi).
  Future<List<String>> connectedDeviceNames() async {
    final nodes = await bridge.connectedNodes();
    return nodes
        .map((n) => (n['displayName'] ?? n['id'] ?? '').toString().trim())
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
  }
}
