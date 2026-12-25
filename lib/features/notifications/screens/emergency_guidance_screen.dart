import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

/// What to do in an emergency, and why alerts never replace urgent care.
class EmergencyGuidanceScreen extends StatelessWidget {
  const EmergencyGuidanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.notifEmergencyTitle))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.emergency_outlined, color: scheme.error),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.notifEmergencyNumbers,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.notifEmergencyBody, style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }
}
