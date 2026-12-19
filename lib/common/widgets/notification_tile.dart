import 'package:material_ui/material_ui.dart';

import '../../../localization/app_localizations.dart';
import '../../features/notifications/models/app_notification.dart';

/// One row in the notification inbox.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final unread = !notification.isRead;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: unread
              ? colors.primary.withValues(alpha: 0.16)
              : colors.surfaceContainerHighest,
          child: Icon(
            unread ? Icons.notifications_active : Icons.notifications_none,
            color: unread ? colors.primary : colors.onSurfaceVariant,
          ),
        ),
        title: Text(
          notification.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        subtitle: Text(
          notification.body.isEmpty
              ? l10n.notificationsRead
              : notification.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (unread)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            IconButton(
              tooltip: l10n.notificationsDelete,
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}
