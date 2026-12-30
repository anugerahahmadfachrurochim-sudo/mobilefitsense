import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/app_card.dart';
import 'package:mobile/localization/app_localizations.dart';

import '../../activity/screens/log_activity_screen.dart';
import '../../body_metrics/screens/body_metrics_screen.dart';
import '../../mindfulness/screens/calm_screen.dart';
import '../../nutrition/screens/nutrition_screen.dart';
import '../../sleep/screens/sleep_screen.dart';
import 'log_health_measurement_screen.dart';

/// Entry point for recording each health domain in the right place.
class RecordingHubScreen extends StatelessWidget {
  const RecordingHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = [
      (
        icon: Icons.monitor_heart_outlined,
        label: l10n.addMeasurement,
        screen: const LogHealthMeasurementScreen(),
      ),
      (
        icon: Icons.accessibility_new,
        label: l10n.bodyMetrics,
        screen: const BodyMetricsScreen(),
      ),
      (
        icon: Icons.restaurant_outlined,
        label: l10n.nutrition,
        screen: const NutritionScreen(),
      ),
      (
        icon: Icons.directions_run_outlined,
        label: l10n.activity,
        screen: const LogActivityScreen(),
      ),
      (
        icon: Icons.bedtime_outlined,
        label: l10n.wellnessSleepTitle,
        screen: const SleepScreen(),
      ),
      (
        icon: Icons.self_improvement_outlined,
        label: l10n.wellnessCalmTitle,
        screen: const CalmScreen(),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.healthRecordingTitle))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.healthRecordingBody, style: const TextStyle(height: 1.45)),
          const SizedBox(height: 16),
          for (final entry in entries) ...[
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(entry.icon),
                title: Text(entry.label),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => entry.screen),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
