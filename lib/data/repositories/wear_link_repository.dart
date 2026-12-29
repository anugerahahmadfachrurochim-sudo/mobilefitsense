import '../../features/wear/services/wear_local_store.dart';
import '../../utils/http/api_client.dart';

class WearPairingCode {
  const WearPairingCode({required this.code, required this.expiresAt});

  final String code;
  final DateTime? expiresAt;

  factory WearPairingCode.fromJson(Map<String, dynamic> json) =>
      WearPairingCode(
        code: (json['code'] ?? '').toString(),
        expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      );
}

class WearLinkedDevice {
  const WearLinkedDevice({
    required this.id,
    required this.deviceName,
    this.email = '',
    this.displayName = '',
    this.createdAt,
    this.lastSeenAt,
  });

  final String id;
  final String deviceName;
  final String email;
  final String displayName;
  final DateTime? createdAt;
  final DateTime? lastSeenAt;

  factory WearLinkedDevice.fromJson(Map<String, dynamic> json) =>
      WearLinkedDevice(
        id: (json['id'] ?? '').toString(),
        deviceName: (json['deviceName'] ?? 'Wear OS').toString(),
        email: (json['email'] ?? '').toString(),
        displayName: (json['displayName'] ?? '').toString(),
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
        lastSeenAt: DateTime.tryParse(json['lastSeenAt']?.toString() ?? ''),
      );
}

/// Calls `/api/wear/...` on the FitSense backend to link a Wear OS smartwatch
/// to the phone's verified Google/Firebase account via a 6-digit pairing code.
class WearLinkRepository {
  const WearLinkRepository({required this.apiClient});

  final ApiClient apiClient;

  Future<WearPairingCode> createPairingCode({String displayName = ''}) async {
    final response = await apiClient.postJson(
      '/api/wear/link/code',
      body: {'displayName': displayName},
    );
    return WearPairingCode.fromJson(response);
  }

  Future<LinkedWearAccount> exchangePairingCode({
    required String code,
    String deviceName = 'Wear OS',
  }) async {
    final response = await apiClient.postJson(
      '/api/wear/link/exchange',
      body: {'code': code, 'deviceName': deviceName},
    );
    return LinkedWearAccount(
      deviceId: (response['deviceId'] ?? '').toString(),
      deviceToken: (response['deviceToken'] ?? '').toString(),
      uid: (response['uid'] ?? '').toString(),
      email: (response['email'] ?? '').toString(),
      displayName: (response['displayName'] ?? '').toString(),
      linkedAt: DateTime.now().toUtc(),
    );
  }

  Future<List<WearLinkedDevice>> listDevices() async {
    final items = await apiClient.getJsonList('/api/wear/devices');
    return items
        .whereType<Map>()
        .map((e) => WearLinkedDevice.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<void> revokeDevice(String id) async {
    await apiClient.deleteJson('/api/wear/devices/$id');
  }

  Future<void> unlinkSelf() async {
    await apiClient.deleteJson('/api/wear/devices/me');
  }
}
