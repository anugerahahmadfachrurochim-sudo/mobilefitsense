import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import '../controllers/notification_controls_controller.dart';
import '../models/app_notification.dart';
import '../models/notification_feed.dart';
import 'notification_detail_screen.dart';
import 'notifications_screen.dart';

/// What the notification switches control, plus the live server inbox.
class NotificationControlsScreen extends StatefulWidget {
  const NotificationControlsScreen({super.key, this.loader});

  /// Optional loader for tests; production uses the bindings.
  final Future<NotificationFeed> Function()? loader;

  @override
  State<NotificationControlsScreen> createState() =>
      _NotificationControlsScreenState();
}

class _NotificationControlsScreenState extends State<NotificationControlsScreen>
    with ReloadOnLocaleChange<NotificationControlsScreen> {
  late final NotificationControlsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = NotificationControlsController(loader: widget.loader);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldReloadForLocale(context)) _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openDetail(AppNotification item) async {
    final repository =
        AppBindingsScope.maybeOf(context)?.notificationRepository;
    if (repository == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationDetailScreen(
          notification: item,
          repository: repository,
        ),
      ),
    );
    if (mounted) await _controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.notificationControls))),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 80),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 64),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 64),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.notificationControls,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final feed = state.data ?? const NotificationFeed();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l10n.notificationControlsBody,
                    style: const TextStyle(height: 1.45),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.mark_email_unread_outlined),
                  title: Text(
                    l10n.notificationUnreadCount(feed.unreadCount),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Text('${feed.items.length}'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: feed.unreadCount == 0
                          ? null
                          : () => _controller.markAllRead(),
                      icon: const Icon(Icons.done_all),
                      label: Text(l10n.notificationMarkAll),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const NotificationsScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.inbox_outlined),
                      label: Text(l10n.notificationOpenInbox),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                l10n.notificationRecent,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (feed.items.isEmpty)
                Text(
                  l10n.notificationsEmpty,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else
                for (final AppNotification item in feed.items.take(5)) ...[
                  Card(
                    child: ListTile(
                      onTap: () => _openDetail(item),
                      leading: const Icon(Icons.notifications_none_outlined),
                      title: Text(item.title),
                      subtitle: Text(
                        item.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          item.isRead
                              ? const Icon(Icons.mark_email_read_outlined)
                              : const Icon(Icons.circle, size: 10),
                          const SizedBox(width: 6),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          );
        },
      ),
    );
  }
}
