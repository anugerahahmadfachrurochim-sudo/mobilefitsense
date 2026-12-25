import '../../features/personalization/models/profile_models.dart';
import '../../utils/http/api_client.dart';
import '../models/api_failure.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

class PersonalizationRepository extends OfflineAwareRepository {
  PersonalizationRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<ProfileDraft> getProfile() async {
    final response = await apiClient.getJson('/api/users/me');
    await cacheWrite('profile', response);
    return ProfileDraft.fromJson(response);
  }

  Future<CachedResult<ProfileDraft>> getProfileCached() {
    return readThrough(
      resource: 'profile',
      fetch: () => apiClient.getJson('/api/users/me'),
      parse: ProfileDraft.fromJson,
    );
  }

  Future<WriteResult> saveProfile(ProfileDraft profile) async {
    final idempotencyKey = OfflineAwareRepository.newIdempotencyKey('profile');
    final body = profile.toJson();
    try {
      await apiClient.putJson(
        '/api/users/me',
        body: body,
        idempotencyKey: idempotencyKey,
      );
      await cacheWrite('profile', body);
      return const WriteResult.online();
    } on ApiFailure catch (failure) {
      final queued = await enqueueOfflineWrite(
        method: 'PUT',
        path: '/api/users/me',
        body: body,
        idempotencyKey: idempotencyKey,
        failure: failure,
      );
      if (queued) return const WriteResult.queued();
      rethrow;
    }
  }
}
