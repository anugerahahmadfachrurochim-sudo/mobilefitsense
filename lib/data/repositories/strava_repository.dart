import '../../features/integrations/models/integration_models.dart';
import '../../utils/http/api_client.dart';

/// Deprecated compatibility repository. Native sport tracking is in Activity.
class StravaRepository {
  StravaRepository({required this.apiClient});
  final ApiClient apiClient;

  Future<StravaStatus> getStatus() async {
    final response = await apiClient.getJson('/api/v1/integrations/strava');
    return StravaStatus.fromJson(response);
  }

  Future<void> disconnect() async {
    await apiClient.deleteJson('/api/v1/integrations/strava');
  }
}
