import '../../features/security/models/security_models.dart';
import '../../utils/http/api_client.dart';

/// Device sessions backed by `/api/sessions`.
class SessionRepository {
  SessionRepository({required this.apiClient});

  final ApiClient apiClient;

  /// Registers this device or refreshes its heartbeat.
  Future<UserSessionModel> touch({
    required String deviceId,
    required String deviceName,
    required String platform,
  }) async {
    final response = await apiClient.postJson(
      '/api/sessions',
      body: {
        'deviceId': deviceId,
        'deviceName': deviceName,
        'platform': platform,
      },
    );
    return UserSessionModel.fromJson(response);
  }

  Future<List<UserSessionModel>> list() async {
    final response = await apiClient.getJson('/api/sessions');
    final items = response['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(UserSessionModel.fromJson)
        .toList(growable: false);
  }

  Future<void> revoke(String id) async {
    await apiClient.deleteJson('/api/sessions/${Uri.encodeComponent(id)}');
  }
}
