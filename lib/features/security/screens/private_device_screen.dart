import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/features/authentication/actions/sign_out_action.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/device/device_info.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import '../controllers/security_controller.dart';
import '../models/security_models.dart';

/// What this device is, which session it owns, and how to leave it safely.
class PrivateDeviceScreen extends StatefulWidget {
  const PrivateDeviceScreen({super.key, this.loader});

  /// Optional loader for tests; production uses [SecurityController].
  final Future<List<UserSessionModel>> Function()? loader;

  @override
  State<PrivateDeviceScreen> createState() => _PrivateDeviceScreenState();
}

class _PrivateDeviceScreenState extends State<PrivateDeviceScreen>
    with ReloadOnLocaleChange<PrivateDeviceScreen> {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final device = DeviceInfoSnapshot.fromContext(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.privateDeviceTitle))),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final state = _controller.state;
          if (state.isLoading || state.isIdle) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [
                  FitSenseLoadingSkeleton(height: 90),
                  SizedBox(height: 12),
                  FitSenseLoadingSkeleton(height: 90),
                ],
              ),
            );
          }
          if (state.hasError) {
            return FitSenseErrorState(
              title: l10n.privateDeviceTitle,
              message: l10n.loadFailedMessage,
              retryLabel: l10n.retry,
              onRetry: _controller.load,
            );
          }
          final sessions = state.data ?? const <UserSessionModel>[];
          final current = sessions.isEmpty ? null : sessions.first;
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              Text(l10n.privateDeviceBody, style: const TextStyle(height: 1.5)),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.phone_android_outlined),
                      title: Text(device.platform),
                      subtitle: Text(l10n.securityPlatform),
                    ),
                    if (current != null) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.wifi_outlined),
                        title: Text(current.ipAddress ?? '--'),
                        subtitle: Text(l10n.ipAddress),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.schedule_outlined),
                        title: Text(AppFormatters.dateTime(current.lastSeenAt)),
                        subtitle: Text(l10n.lastSeen),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => confirmSignOut(context, l10n),
                icon: const Icon(Icons.logout),
                label: Text(l10n.securitySignOut),
              ),
            ],
          );
        },
      ),
    );
  }
}
