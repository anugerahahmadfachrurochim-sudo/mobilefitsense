import 'package:material_ui/material_ui.dart';

import 'package:mobile/data/services/device_settings_service.dart';
import 'package:mobile/localization/app_localizations.dart';

/// Explains the notification permission and opens the system settings.
class NotificationPermissionScreen extends StatelessWidget {
  const NotificationPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.notifPermissionTitle))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Text(l10n.notifPermissionBody, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () async {
              final opened = await const DeviceSettingsService()
                  .openNotificationSettings();
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.notifSettingsUnavailable)),
                );
              }
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: Text(l10n.notifOpenSettings),
          ),
        ],
      ),
    );
  }
}
