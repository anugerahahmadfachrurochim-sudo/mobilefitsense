import '../../utils/http/api_client.dart';

class MotionPredictionRepository {
  const MotionPredictionRepository({required this.apiClient});

  final ApiClient apiClient;

  Future<Map<String, dynamic>> predictFallback({
    required String windowId,
    required List<Map<String, dynamic>> samples,
  }) {
    return apiClient.postJson(
      '/api/activity/fallback-prediction',
      body: {'windowId': windowId, 'samples': samples},
      idempotencyKey: windowId,
    );
  }
}
