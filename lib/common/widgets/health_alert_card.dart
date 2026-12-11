import 'package:material_ui/material_ui.dart';

import 'package:mobile/features/health/models/health_model.dart';

class HealthAlertCard extends StatelessWidget {
  const HealthAlertCard({super.key, required this.alert});

  final HealthAlertModel alert;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (icon, color) = switch (alert.severity) {
      HealthAlertSeverity.emergency => (Icons.emergency_outlined, colors.error),
      HealthAlertSeverity.high => (Icons.warning_amber_outlined, Colors.orange),
      HealthAlertSeverity.normal => (Icons.info_outline, colors.primary),
      HealthAlertSeverity.info => (Icons.info_outline, colors.onSurfaceVariant),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    alert.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Chip(
                  label: Text(alert.severity.name.toUpperCase()),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(alert.message, style: const TextStyle(height: 1.45)),
            if (alert.recommendedAction.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                alert.recommendedAction,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            if (alert.disclaimer.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                alert.disclaimer,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
