import '../models/app_text_bundle.dart';
import '../../utils/http/api_client.dart';

/// Loads the bilingual UI catalog from the backend.
///
/// The catalog is public read-only content, so it deliberately bypasses the
/// user-scoped cache used by fitness data repositories.
class AppTextRepository {
  AppTextRepository({required this.apiClient});

  final ApiClient apiClient;

  Future<AppTextBundle> fetch({String? page}) async {
    final response = await apiClient.getJson(
      '/api/content/text',
      queryParameters: page == null ? null : {'page': page},
    );
    return AppTextBundle.fromJson(response);
  }
}
