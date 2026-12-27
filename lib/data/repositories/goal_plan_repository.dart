import '../../features/goals/models/goal_plan_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';
import 'goal_plan_fallback.dart';

class GoalPlanRepository extends OfflineAwareRepository {
  GoalPlanRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<GoalPlanModel> getPlan(String goal) async {
    _validateGoal(goal);
    try {
      final response = await apiClient.getJson('/api/goals/plans/$goal');
      await cacheWrite(_resource(goal), response);
      return GoalPlanModel.fromJson(response);
    } on ApiFailure catch (failure) {
      if (!isGoalPlanUnavailable(failure)) rethrow;
      return GoalPlanFallback.forGoal(
        goal,
        locale: apiClient.localeProvider?.call() ?? 'id',
      );
    }
  }

  Future<GoalPlanModel> getRecommended() async {
    try {
      final response = await apiClient.getJson('/api/goals/plans/recommended');
      await cacheWrite('goal_plan_recommended', response);
      return GoalPlanModel.fromJson(response);
    } on ApiFailure catch (failure) {
      if (!isGoalPlanUnavailable(failure)) rethrow;
      return GoalPlanFallback.forGoal(
        'gain_muscle',
        locale: apiClient.localeProvider?.call() ?? 'id',
      );
    }
  }

  Future<CachedResult<GoalPlanModel>> getPlanCached(String goal) {
    _validateGoal(goal);
    return readThrough(
      resource: _resource(goal),
      fetch: () => apiClient.getJson('/api/goals/plans/$goal'),
      parse: GoalPlanModel.fromJson,
    );
  }

  Future<GoalPlanModel> updateStep({
    required String goal,
    required String stepId,
    required bool completed,
  }) async {
    _validateGoal(goal);
    if (stepId.trim().isEmpty) {
      throw const FormatException('Step id is required');
    }
    final path = '/api/goals/plans/$goal/steps/${Uri.encodeComponent(stepId)}';
    final body = {'completed': completed};
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey(
      'goal_step',
    );
    try {
      final response = await apiClient.putJson(
        path,
        body: body,
        idempotencyKey: idempotencyKey,
      );
      await cacheWrite(_resource(goal), response);
      return GoalPlanModel.fromJson(response);
    } on ApiFailure catch (failure) {
      if (isGoalPlanUnavailable(failure)) {
        final local = GoalPlanFallback.forGoal(
          goal,
          locale: apiClient.localeProvider?.call() ?? 'id',
        );
        return GoalPlanFallback.markCompleted(local, stepId, completed);
      }
      final queued = await enqueueOfflineWrite(
        method: 'PUT',
        path: path,
        body: body,
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) throw const QueuedWriteException('goal_plan.step');
      rethrow;
    }
  }

  String _resource(String goal) => 'goal_plan_$goal';

  bool isGoalPlanUnavailable(ApiFailure failure) =>
      failure.statusCode != null && failure.statusCode! >= 500 ||
      OfflineAwareRepository.isConnectivityFailure(failure);

  void _validateGoal(String goal) {
    final ok = RegExp(r'^[a-z0-9_\-]{2,64}$').hasMatch(goal);
    if (!ok) {
      throw const FormatException('Unsupported goal');
    }
  }
}
