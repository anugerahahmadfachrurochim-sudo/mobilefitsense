import '../../features/activity/models/activity_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

class ActivityRepository extends OfflineAwareRepository {
  ActivityRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<ActivityOverview> getOverview({DateTime? from, DateTime? to}) async {
    final response = await _fetchOverview(from: from, to: to);
    await cacheWrite(_resource(from: from, to: to), response);
    return ActivityOverview.fromJson(response);
  }

  Future<CachedResult<ActivityOverview>> getOverviewCached({
    DateTime? from,
    DateTime? to,
  }) {
    return readThrough(
      resource: _resource(from: from, to: to),
      fetch: () => _fetchOverview(from: from, to: to),
      parse: ActivityOverview.fromJson,
    );
  }

  Future<Map<String, dynamic>> getAnalysis({
    DateTime? from,
    DateTime? to,
  }) {
    return apiClient.getJson(
      '/api/activity/analysis',
      queryParameters: {
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
      },
    );
  }

  Future<ActivityRecord> logActivity(
    ActivityLogInput input, {
    String? idempotencyKey,
  }) async {
    final resolvedIdempotencyKey =
        idempotencyKey ?? OfflineAwareRepository.newIdempotencyKey('activity');
    try {
      final response = await apiClient.postJson(
        '/api/activity',
        body: input.toJson(),
        idempotencyKey: resolvedIdempotencyKey,
      );
      return ActivityRecord.fromJson(response);
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'POST',
        path: '/api/activity',
        body: input.toJson(),
        idempotencyKey: resolvedIdempotencyKey,
        failure: failure,
      );
      if (queued) {
        throw const QueuedWriteException('activity.create');
      }
      rethrow;
    }
  }

  /// Removes one logged activity from the backend for this user.
  Future<void> deleteActivity(String id) async {
    await apiClient.deleteJson('/api/activity/$id');
  }

  Future<Map<String, dynamic>> _fetchOverview({DateTime? from, DateTime? to}) {
    return apiClient.getJson(
      '/api/activity/overview',
      queryParameters: {
        if (from != null) 'from': from.toUtc().toIso8601String(),
        if (to != null) 'to': to.toUtc().toIso8601String(),
      },
    );
  }

  String _resource({DateTime? from, DateTime? to}) {
    if (from == null && to == null) return 'activity_overview';
    final start = from?.toUtc().toIso8601String() ?? 'all';
    final end = to?.toUtc().toIso8601String() ?? 'all';
    return 'activity_overview_${start}_$end';
  }
}
