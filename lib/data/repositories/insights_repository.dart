import '../../features/insights/models/insight_models.dart';
import '../../utils/http/api_client.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

class InsightsRepository extends OfflineAwareRepository {
  InsightsRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<InsightFeedModel> getFeed() async {
    final response = await apiClient.getJson('/api/insights');
    await cacheWrite('insights', response);
    return InsightFeedModel.fromJson(response);
  }

  Future<CachedResult<InsightFeedModel>> getFeedCached() {
    return readThrough(
      resource: 'insights',
      fetch: () => apiClient.getJson('/api/insights'),
      parse: InsightFeedModel.fromJson,
    );
  }
}
