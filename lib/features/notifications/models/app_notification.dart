/// One in-app notification returned by the backend.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.route,
    required this.isRead,
    this.createdAt,
    this.readAt,
  });

  final String id;
  final String category;
  final String title;
  final String body;
  final String route;
  final bool isRead;
  final DateTime? createdAt;
  final DateTime? readAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      category: json['category'] as String? ?? 'general',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      route: json['route'] as String? ?? '',
      isRead: json['isRead'] == true,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
      readAt: DateTime.tryParse(json['readAt'] as String? ?? ''),
    );
  }

  AppNotification copyWith({bool? isRead, DateTime? readAt}) {
    return AppNotification(
      id: id,
      category: category,
      title: title,
      body: body,
      route: route,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      readAt: readAt ?? this.readAt,
    );
  }
}
