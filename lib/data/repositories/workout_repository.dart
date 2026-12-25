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

  Future<WorkoutOverview> getOverview({String? category}) async {
    final response = await _fetchOverview(category);
    await cacheWrite(_overviewResource(category), response);
    return WorkoutOverview.fromJson(response);
  }

  Future<CachedResult<WorkoutOverview>> getOverviewCached({String? category}) {
    return readThrough(
      resource: _overviewResource(category),
      fetch: () => _fetchOverview(category),
      parse: WorkoutOverview.fromJson,
    );
  }

  Future<Map<String, dynamic>> _fetchOverview(String? category) {
    return apiClient.getJson(
      '/api/workouts/overview',
      queryParameters: {
        if (category != null && category.isNotEmpty) 'category': category,
      },
    );
  }

  String _overviewResource(String? category) =>
      category == null || category.isEmpty
      ? 'workout_overview'
      : 'workout_overview_$category';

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
