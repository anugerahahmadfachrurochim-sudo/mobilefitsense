import 'package:flutter/foundation.dart';

import '../../../data/repositories/notification_repository.dart';
import '../models/app_notification.dart';
import '../models/notification_feed.dart';

/// Holds the notification inbox for one screen and exposes read/delete
/// mutations. The backend stays the source of truth after every write.
class NotificationController extends ChangeNotifier {
  NotificationController({required this.repository});

  final NotificationRepository repository;

  NotificationFeed _feed = const NotificationFeed();
  bool _loading = false;
  String? _error;
  bool _disposed = false;

  NotificationFeed get feed => _feed;
  List<AppNotification> get items => _feed.items;
  int get unreadCount => _feed.unreadCount;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      _feed = await repository.list();
    } catch (_) {
      _error = 'load';
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;
    try {
      _replace(await repository.markRead(notification.id));
    } catch (_) {
      _error = 'read';
    }
    _notify();
  }

  Future<void> markAllRead() async {
    try {
      await repository.markAllRead();
      _feed = await repository.list();
    } catch (_) {
      _error = 'read';
    }
    _notify();
  }

  Future<void> delete(AppNotification notification) async {
    try {
      await repository.delete(notification.id);
      final remaining = _feed.items
          .where((item) => item.id != notification.id)
          .toList(growable: false);
      _feed = NotificationFeed(
        items: remaining,
        unreadCount: remaining.where((item) => !item.isRead).length,
      );
    } catch (_) {
      _error = 'delete';
    }
    _notify();
  }

  void _replace(AppNotification updated) {
    final items = [
      for (final item in _feed.items)
        if (item.id == updated.id) updated else item,
    ];
    _feed = NotificationFeed(
      items: items,
      unreadCount: items.where((item) => !item.isRead).length,
    );
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
