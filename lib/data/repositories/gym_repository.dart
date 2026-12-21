import '../../features/gym/models/gym_models.dart';
import '../../utils/http/api_client.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

/// Gym catalog backed by `GET /api/gym/overview`.
class GymRepository extends OfflineAwareRepository {
  GymRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<GymCatalog> getOverview() async {
    final response = await apiClient.getJson('/api/gym/overview');
    await cacheWrite('gym_overview', response);
    return GymCatalog.fromJson(response);
  }

  Future<CachedResult<GymCatalog>> getOverviewCached() {
    return readThrough(
      resource: 'gym_overview',
      fetch: () => apiClient.getJson('/api/gym/overview'),
      parse: GymCatalog.fromJson,
    );
  }
}
