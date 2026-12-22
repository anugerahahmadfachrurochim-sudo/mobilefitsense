import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';

import '../models/security_models.dart';

/// Full details of one device session, with revoke for other devices.
class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({
    super.key,
    required this.session,
    this.isCurrent = false,
    this.revoker,
  });

  final UserSessionModel session;
  final bool isCurrent;

  /// Revokes the session on the backend; the page pops with `true` on success.
  final Future<void> Function(String id)? revoker;

  Future<void> _revoke(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.revokeSession),
        content: Text(l10n.revokeConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.revokeSession),
          ),
        ],
      ),
    );
    if (confirmed != true || revoker == null) return;
    await revoker!(session.id);
    if (context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.securitySessionDetail)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    isCurrent
                        ? Icons.phone_android_outlined
                        : Icons.devices_other_outlined,
                  ),
                  title: Text(
                    session.deviceName.isEmpty
                        ? session.platform
                        : session.deviceName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(session.platform),
                  trailing: isCurrent
                      ? Chip(label: Text(l10n.currentDevice))
                      : null,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.wifi_outlined),
                  title: Text(session.ipAddress ?? '--'),
                  subtitle: Text(l10n.ipAddress),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.login_outlined),
                  title: Text(AppFormatters.dateTime(session.createdAt)),
                  subtitle: Text(l10n.sessionCreated),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.schedule_outlined),
                  title: Text(AppFormatters.dateTime(session.lastSeenAt)),
                  subtitle: Text(l10n.lastSeen),
                ),
              ],
            ),
          ),
          if (!isCurrent) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: revoker == null ? null : () => _revoke(context),
              icon: const Icon(Icons.logout),
              label: Text(l10n.revokeSession),
            ),
          ] else ...[
            const SizedBox(height: 16),
            Text(
              l10n.privateDeviceBody,
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
