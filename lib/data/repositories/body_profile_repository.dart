import '../../features/body_metrics/models/body_metric_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import '../repositories/repository_support.dart';

class BodyProfileRepository extends OfflineAwareRepository {
  BodyProfileRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<BodyProfile?> get() async {
    try {
      final response = await apiClient.getJson('/api/body-profile');
      await cacheWrite('body_profile', response);
      return BodyProfile.fromJson(response);
    } on ApiFailure catch (failure) {
      if (failure.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<BodyProfile> save(BodyProfileInput input) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('body-profile');
    final body = input.toJson();
    try {
      final response = await apiClient.putJson(
        '/api/body-profile',
        body: body,
        idempotencyKey: idempotencyKey,
      );
      await cacheWrite('body_profile', response);
      return BodyProfile.fromJson(response);
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'PUT',
        path: '/api/body-profile',
        body: body,
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) throw const QueuedWriteException('body_profile.save');
      rethrow;
    }
  }
}
