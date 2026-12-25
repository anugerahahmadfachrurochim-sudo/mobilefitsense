import '../../features/home/models/home_model.dart';
import '../../utils/http/api_client.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

class HomeRepository extends OfflineAwareRepository {
  HomeRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<HomeModel> getHome() async {
    final response = await apiClient.getJson('/api/home');
    await cacheWrite('home', response);
    return HomeModel.fromJson(response);
  }

  Future<CachedResult<HomeModel>> getHomeCached() {
    return readThrough(
      resource: 'home',
      fetch: () => apiClient.getJson('/api/home'),
      parse: HomeModel.fromJson,
    );
  }
}
