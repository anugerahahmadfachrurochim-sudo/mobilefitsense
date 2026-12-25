import '../../features/progress/models/progress_models.dart';
import '../../utils/http/api_client.dart';
import '../models/cached_result.dart';
import 'repository_support.dart';

class ProgressRepository extends OfflineAwareRepository {
  ProgressRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<ProgressOverview> getOverview({int weeks = 1}) async {
    final response = await _fetch(weeks);
    await cacheWrite(_resource(weeks), response);
    return ProgressOverview.fromJson(response);
  }

  Future<CachedResult<ProgressOverview>> getOverviewCached({int weeks = 1}) {
    return readThrough(
      resource: _resource(weeks),
      fetch: () => _fetch(weeks),
      parse: ProgressOverview.fromJson,
    );
  }

  Future<Map<String, dynamic>> _fetch(int weeks) {
    return apiClient.getJson(
      '/api/progress/overview',
      queryParameters: {'weeks': weeks.toString()},
    );
  }

  String _resource(int weeks) => 'progress_overview_$weeks';
}
