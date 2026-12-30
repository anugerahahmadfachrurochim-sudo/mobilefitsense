import '../../features/sleep/models/sleep_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import 'repository_support.dart';

class SleepRepository extends OfflineAwareRepository {
  SleepRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<SleepSummary> getSummary({int days = 7}) async {
    final response = await apiClient.getJson(
      '/api/sleep/summary',
      queryParameters: {'days': '$days'},
    );
    await cacheWrite('sleep_summary_$days', response);
    return SleepSummary.fromJson(response);
  }

  Future<SleepSession> logSession(SleepSessionInput input) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('sleep');
    try {
      final response = await apiClient.postJson(
        '/api/sleep/sessions',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
      );
      return SleepSession.fromJson(response);
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'POST',
        path: '/api/sleep/sessions',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) throw const QueuedWriteException('sleep.create');
      rethrow;
    }
  }

  Future<void> deleteSession(String id) async {
    await apiClient.deleteJson('/api/sleep/sessions/$id');
  }

  Future<Map<String, dynamic>> getAnalysis({int days = 7}) {
    return apiClient.getJson(
      '/api/sleep/analysis',
      queryParameters: {'days': '$days'},
    );
  }
}
