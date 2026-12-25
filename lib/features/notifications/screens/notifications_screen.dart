import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/repositories/notification_repository.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/locale/reload_on_locale.dart';
import '../controllers/notification_controller.dart';
import '../models/app_notification.dart';

import 'package:mobile/common/widgets/notification_tile.dart';

import 'notification_detail_screen.dart';

/// Notification inbox: list, mark read, delete, and open detail.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.repository});

  final NotificationRepository? repository;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with ReloadOnLocaleChange<NotificationsScreen> {
  NotificationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final repository =
        widget.repository ??
        AppBindingsScope.maybeOf(context)?.notificationRepository;
    if (repository == null) return;
    _controller ??= NotificationController(repository: repository);
    if (shouldReloadForLocale(context)) _controller!.load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _openDetail(AppNotification notification) async {
    final controller = _controller;
    if (controller == null) return;
    await controller.markRead(notification);
    if (!mounted) return;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => NotificationDetailScreen(
          notification: notification.copyWith(isRead: true),
          repository: controller.repository,
        ),
      ),
    );
    if (mounted) await controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(
        title: Text(titleCase(l10n.notifications)),
        actions: [
          if (controller != null)
            AnimatedBuilder(
              animation: controller,
              builder: (context, _) => controller.unreadCount == 0
                  ? const SizedBox.shrink()
                  : IconButton(
                      tooltip: l10n.notificationsMarkAllRead,
                      onPressed: controller.markAllRead,
                      icon: const Icon(Icons.done_all),
                    ),
            ),
        ],
      ),
      body: controller == null
          ? Center(child: Text(l10n.notificationsUnavailable))
          : AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                if (controller.loading && controller.items.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.error != null && controller.items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.loadFailedMessage),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: controller.load,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  );
                }
                if (controller.items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.notifications_none, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            l10n.notificationsEmpty,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.notificationsEmptyMessage,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: controller.load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: controller.items.length,
                    itemBuilder: (context, index) {
                      final notification = controller.items[index];
                      return NotificationTile(
                        notification: notification,
                        onTap: () => _openDetail(notification),
                        onDelete: () => controller.delete(notification),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
