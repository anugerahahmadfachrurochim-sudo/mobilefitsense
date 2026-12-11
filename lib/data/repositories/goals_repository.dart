import '../../features/goals/models/goal_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

class GoalsRepository extends OfflineAwareRepository {
  GoalsRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<FitnessGoals> getGoals() async {
    final response = await apiClient.getJson('/api/v1/goals');
    await cacheWrite('goals', response);
    return FitnessGoals.fromJson(response);
  }

  Future<CachedResult<FitnessGoals>> getGoalsCached() {
    return readThrough(
      resource: 'goals',
      fetch: () => apiClient.getJson('/api/v1/goals'),
      parse: FitnessGoals.fromJson,
    );
  }

  Future<WriteResult> saveGoals(FitnessGoals goals) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('goals');
    final body = goals.toJson();
    try {
      await apiClient.putJson(
        '/api/v1/goals',
        body: body,
        idempotencyKey: idempotencyKey,
      );
      await cacheWrite('goals', body);
      return const WriteResult.online();
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'PUT',
        path: '/api/v1/goals',
        body: body,
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) return const WriteResult.queued();
      rethrow;
    }
  }
}

