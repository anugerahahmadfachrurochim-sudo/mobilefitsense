import '../../features/workout/models/workout_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

class WorkoutRepository extends OfflineAwareRepository {
  WorkoutRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<WorkoutOverview> getOverview() async {
    final response = await apiClient.getJson('/api/workouts/overview');
    await cacheWrite('workout_overview', response);
    return WorkoutOverview.fromJson(response);
  }

  Future<CachedResult<WorkoutOverview>> getOverviewCached() {
    return readThrough(
      resource: 'workout_overview',
      fetch: () => apiClient.getJson('/api/workouts/overview'),
      parse: WorkoutOverview.fromJson,
    );
  }

  /// Completed session history from `GET /api/workouts/sessions`.
  Future<List<WorkoutSessionModel>> getSessions() async {
    final response = await apiClient.getJson('/api/workouts/sessions');
    final items = response['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(WorkoutSessionModel.fromJson)
        .toList(growable: false);
  }

  Future<WriteResult> saveSession(WorkoutSessionInput input) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('workout');
    try {
      await apiClient.postJson(
        '/api/workouts/sessions',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
      );
      return const WriteResult.online();
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'POST',
        path: '/api/workouts/sessions',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) return const WriteResult.queued();
      rethrow;
    }
  }
}
