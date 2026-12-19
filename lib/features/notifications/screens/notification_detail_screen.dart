import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/notification_repository.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/formatters/app_formatters.dart';
import '../models/app_notification.dart';
import '../notification_router.dart';

/// Full notification view with read, delete, and deep-link actions.
class NotificationDetailScreen extends StatefulWidget {
  const NotificationDetailScreen({
    super.key,
    required this.notification,
    required this.repository,
  });

  final AppNotification notification;
  final NotificationRepository repository;

  @override
  State<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  late AppNotification _notification = widget.notification;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markRead());
  }

  Future<void> _markRead() async {
    if (_notification.isRead) return;
    try {
      final updated = await widget.repository.markRead(_notification.id);
      if (mounted) setState(() => _notification = updated);
    } catch (_) {
      // The detail stays readable even if the read receipt fails.
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.notificationsDelete),
        content: Text(_notification.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.notificationsDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await widget.repository.delete(_notification.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.loadFailedMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final createdAt = _notification.createdAt;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsDetail),
        actions: [
          IconButton(
            tooltip: l10n.notificationsDelete,
            onPressed: _busy ? null : _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(label: Text(_notification.category)),
            const SizedBox(height: 10),
            Text(
              _notification.title,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              [
                if (createdAt != null) AppFormatters.date(createdAt.toLocal()),
                _notification.isRead
                    ? l10n.notificationsRead
                    : l10n.notificationsUnread,
              ].join(' · '),
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
            ),
            const Divider(height: 32),
            Text(
              _notification.body.isEmpty
                  ? l10n.notificationsEmptyMessage
                  : _notification.body,
              style: const TextStyle(height: 1.6),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    NotificationRouter.open(context, _notification.route),
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.notificationsOpen),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
