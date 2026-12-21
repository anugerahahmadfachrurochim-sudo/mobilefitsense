import '../../features/fitness/models/fitness_models.dart';
import '../../utils/http/api_client.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

/// Fitness catalog backed by `GET /api/fitness/overview`.
class FitnessRepository extends OfflineAwareRepository {
  FitnessRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<FitnessCatalog> getOverview() async {
    final response = await apiClient.getJson('/api/fitness/overview');
    await cacheWrite('fitness_overview', response);
    return FitnessCatalog.fromJson(response);
  }

  Future<CachedResult<FitnessCatalog>> getOverviewCached() {
    return readThrough(
      resource: 'fitness_overview',
      fetch: () => apiClient.getJson('/api/fitness/overview'),
      parse: FitnessCatalog.fromJson,
    );
  }
}
