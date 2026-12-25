import '../../features/body_metrics/models/body_metric_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

class BodyMetricsRepository extends OfflineAwareRepository {
  BodyMetricsRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<List<BodyMetric>> list() async {
    final response = await apiClient.getJson('/api/body-metrics');
    await cacheWrite('body_metrics', response);
    return _parse(response);
  }

  Future<CachedResult<List<BodyMetric>>> listCached() {
    return readThrough(
      resource: 'body_metrics',
      fetch: () => apiClient.getJson('/api/body-metrics'),
      parse: _parse,
    );
  }

  Future<BodyMetric> add(BodyMetricInput input) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('body');
    try {
      final response = await apiClient.postJson(
        '/api/body-metrics',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
      );
      return BodyMetric.fromJson(response);
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'POST',
        path: '/api/body-metrics',
        body: input.toJson(),
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) {
        throw const QueuedWriteException('body_metrics.create');
      }
      rethrow;
    }
  }

  Future<BodyMetric> update(String id, BodyMetricInput input) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('body');
    final path = '/api/body-metrics/$id';
    final body = input.toJson();
    try {
      final response = await apiClient.putJson(
        path,
        body: body,
        idempotencyKey: idempotencyKey,
      );
      return BodyMetric.fromJson(response);
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'PUT',
        path: path,
        body: body,
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) throw const QueuedWriteException('body_metrics.update');
      rethrow;
    }
  }

  Future<BodyMetric> delete(String id) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('body');
    final response = await apiClient.deleteJson(
      '/api/body-metrics/$id',
      idempotencyKey: idempotencyKey,
    );
    return BodyMetric.fromJson(response);
  }

  List<BodyMetric> _parse(Map<String, dynamic> response) {
    final items = response['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map(BodyMetric.fromJson)
        .toList(growable: false);
  }
}
