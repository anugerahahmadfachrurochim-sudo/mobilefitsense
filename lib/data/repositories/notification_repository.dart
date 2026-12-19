import '../../features/notifications/models/app_notification.dart';
import '../../features/notifications/models/notification_feed.dart';
import '../../utils/http/api_client.dart';

/// Reads and mutates the signed-in user's notification inbox.
class NotificationRepository {
  NotificationRepository({required this.apiClient});

  final ApiClient apiClient;

  Future<NotificationFeed> list({bool unreadOnly = false}) async {
    final response = await apiClient.getJson(
      '/api/notifications',
      queryParameters: unreadOnly ? {'unreadOnly': 'true'} : null,
    );
    return NotificationFeed.fromJson(response);
  }

  Future<AppNotification> detail(String id) async {
    final response = await apiClient.getJson('/api/notifications/$id');
    return AppNotification.fromJson(response);
  }

  Future<AppNotification> markRead(String id) async {
    final response = await apiClient.putJson('/api/notifications/$id/read');
    return AppNotification.fromJson(response);
  }

  Future<void> markAllRead() async {
    await apiClient.putJson('/api/notifications/read-all');
  }

  Future<AppNotification> delete(String id) async {
    final response = await apiClient.deleteJson('/api/notifications/$id');
    return AppNotification.fromJson(response);
  }
}
