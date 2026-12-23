import '../../utils/http/api_client.dart';
import '../models/support_models.dart';

/// Sends support messages to the backend, which stores them in the database.
class SupportRepository {
  SupportRepository({required this.apiClient});

  final ApiClient apiClient;

  Future<void> submit(SupportRequestInput input) async {
    await apiClient.postJson('/api/support', body: input.toJson());
  }
}
