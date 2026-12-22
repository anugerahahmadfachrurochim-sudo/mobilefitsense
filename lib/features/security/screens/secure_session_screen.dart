import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import '../controllers/security_controller.dart';
import '../models/security_models.dart';
import 'session_detail_screen.dart';

/// Every active device session, with the current one marked and the others
/// revocable.
class SecureSessionScreen extends StatefulWidget {
  const SecureSessionScreen({super.key, this.loader});

  /// Optional loader for tests; production uses [SecurityController].
  final Future<List<UserSessionModel>> Function()? loader;

  @override
  State<SecureSessionScreen> createState() => _SecureSessionScreenState();
}

class _SecureSessionScreenState extends State<SecureSessionScreen>
    with ReloadOnLocaleChange<SecureSessionScreen> {
  late final SecurityController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SecurityController(loader: widget.loader);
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

  Future<void> _openDetail(UserSessionModel session, bool current) async {
    final l10n = AppLocalizations.of(context);
    final revoked = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => SessionDetailScreen(
          session: session,
          isCurrent: current,
          revoker: _controller.revoke,
        ),
      ),
    );
    if (revoked == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.sessionRevoked)));
    }
  }

  Future<void> _revoke(UserSessionModel session) async {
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
    if (confirmed != true || !mounted) return;
    try {
      await _controller.revoke(session.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.sessionRevoked)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.saveFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.secureSessionTitle)),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 72),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 72),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.secureSessionTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final sessions = state.data ?? const <UserSessionModel>[];
          if (sessions.isEmpty) {
            return FitSenseEmptyState(
              icon: Icons.devices_outlined,
              title: l10n.secureSessionTitle,
              message: l10n.noSessions,
            );
          }
          return RefreshIndicator(
            onRefresh: _controller.load,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              itemCount: sessions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final session = sessions[index];
                final current = index == 0;
                return Card(
                  child: ListTile(
                    onTap: () => _openDetail(session, current),
                    leading: Icon(
                      current
                          ? Icons.phone_android_outlined
                          : Icons.devices_other_outlined,
                    ),
                    title: Text(
                      session.deviceName.isEmpty
                          ? session.platform
                          : session.deviceName,
                    ),
                    subtitle: Text(
                      '${session.platform} • ${session.ipAddress ?? '--'}\n'
                      '${l10n.lastSeen}: '
                      '${AppFormatters.dateTime(session.lastSeenAt)}',
                    ),
                    isThreeLine: true,
                    trailing: current
                        ? Chip(label: Text(l10n.currentDevice))
                        : IconButton(
                            tooltip: l10n.revokeSession,
                            icon: const Icon(Icons.logout),
                            onPressed: () => _revoke(session),
                          ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
