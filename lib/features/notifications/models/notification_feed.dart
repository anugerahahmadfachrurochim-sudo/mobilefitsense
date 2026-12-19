import 'app_notification.dart';

/// The notification inbox plus its unread counter.
class NotificationFeed {
  const NotificationFeed({this.items = const [], this.unreadCount = 0});

  final List<AppNotification> items;
  final int unreadCount;

  factory NotificationFeed.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return NotificationFeed(
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (item) =>
                      AppNotification.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList(growable: false)
          : const [],
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }
}
