import '../../features/mindfulness/models/mindfulness_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import 'repository_support.dart';

class MindfulnessRepository extends OfflineAwareRepository {
  MindfulnessRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<MindfulnessSummary> getSummary({int days = 7}) async {
    final response = await apiClient.getJson(
      '/api/mindfulness/summary',
      queryParameters: {'days': '$days'},
    );
    await cacheWrite('mindfulness_summary_$days', response);
    return MindfulnessSummary.fromJson(response);
  }

  Future<MindfulnessSession> logSession(MindfulnessSessionInput input) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('calm');
    try {
      final response = await apiClient.postJson(
        '/api/mindfulness/sessions',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
      );
      return MindfulnessSession.fromJson(response);
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'POST',
        path: '/api/mindfulness/sessions',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) throw const QueuedWriteException('mindfulness.create');
      rethrow;
    }
  }

  Future<void> deleteSession(String id) async {
    await apiClient.deleteJson('/api/mindfulness/sessions/$id');
  }

  Future<Map<String, dynamic>> getAnalysis({int days = 7}) {
    return apiClient.getJson(
      '/api/mindfulness/analysis',
      queryParameters: {'days': '$days'},
    );
  }
}
