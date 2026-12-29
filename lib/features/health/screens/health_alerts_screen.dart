import 'package:material_ui/material_ui.dart';
import 'package:mobile/common/styles/app_styles.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/health_alert_card.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/localization/app_localizations.dart';

class HealthAlertsScreen extends StatelessWidget {
  const HealthAlertsScreen({super.key, required this.alerts});

  final List<HealthAlertModel> alerts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.healthAlerts))),
      body: alerts.isEmpty
          ? FitSenseEmptyState(
              title: l10n.noHealthAlerts,
              message: l10n.noHealthAlertsMessage,
              icon: Icons.verified_outlined,
            )
          : ListView(
              padding: AppStyles.pagePadding,
              children: alerts
                  .map(
                    (alert) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: HealthAlertCard(alert: alert),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}
