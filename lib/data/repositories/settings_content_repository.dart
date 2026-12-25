import '../models/cached_result.dart';
import '../models/settings_content.dart';
import '../../utils/http/api_client.dart';
import 'repository_support.dart';

class SettingsContentRepository extends OfflineAwareRepository {
  SettingsContentRepository({
    required this.apiClient,
    super.cacheService,
    super.syncService,
    super.uidProvider,
  });

  final ApiClient apiClient;

  Future<SettingsContentPage> getPage({
    required String page,
    required String locale,
  }) async {
    final response = await apiClient.getJson(
      '/api/content/settings',
      queryParameters: {'page': page, 'locale': locale},
    );
    final content = SettingsContentPage.fromJson(response);
    if (content.items.isNotEmpty) {
      await cacheWrite(_resource(page, locale), response);
    }
    return content;
  }

  Future<CachedResult<SettingsContentPage>> getPageCached({
    required String page,
    required String locale,
  }) {
    return readThrough(
      resource: _resource(page, locale),
      fetch: () => apiClient.getJson(
        '/api/content/settings',
        queryParameters: {'page': page, 'locale': locale},
      ),
      parse: SettingsContentPage.fromJson,
    );
  }

  String _resource(String page, String locale) =>
      'settings_content_${locale}_$page';
}
