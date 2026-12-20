import 'package:material_ui/material_ui.dart';

import 'package:mobile/features/activity/activity_labels.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';

/// Full contents of one recorded activity.
///
/// Every value comes from the record returned by backendfitsense; fields the
/// backend did not store are hidden instead of filled with placeholders.
class ActivityDetailScreen extends StatelessWidget {
  const ActivityDetailScreen({super.key, required this.record});

  final ActivityRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.activityDetails)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Icon(
                      activityKindIcon(record.kind),
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activityKindLabel(record.kind, l10n),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${AppFormatters.date(record.startedAt)} • '
                          '${AppFormatters.time(record.startedAt)}',
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.category_outlined,
                  label: l10n.activityType,
                  value: activityKindLabel(record.kind, l10n),
                ),
                if (record.title.isNotEmpty &&
                    record.title != activityKindLabel(record.kind, l10n)) ...[
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.badge_outlined,
                    label: l10n.recordedTitle,
                    value: record.title,
                  ),
                ],
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.timer_outlined,
                  label: l10n.duration,
                  value: '${record.durationMinutes} ${l10n.minutes}',
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.local_fire_department_outlined,
                  label: l10n.caloriesBurned,
                  value: _caloriesLabel(l10n),
                ),
                if (record.averageHeartRate != null) ...[
                  const Divider(height: 1),
                  _DetailRow(
                    icon: Icons.favorite_outline,
                    label: l10n.heartRate,
                    value: '${record.averageHeartRate} ${l10n.bpmUnit}',
                  ),
                ],
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.cloud_outlined,
                  label: l10n.dataSource,
                  value: _sourceLabel(record.source, l10n),
                ),
                const Divider(height: 1),
                _DetailRow(
                  icon: Icons.fingerprint,
                  label: l10n.activityRecordId,
                  value: record.id,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _caloriesLabel(AppLocalizations l10n) {
    final value = record.calories;
    final text = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
    return '$text ${l10n.caloriesUnit}';
  }

  static String _sourceLabel(String source, AppLocalizations l10n) =>
      switch (source) {
        'manual' => l10n.sourceManual,
        'sensor' => l10n.sourceSensor,
        'wearable' => l10n.sourceWearable,
        'gps' => l10n.sourceGps,
        'activity_sync' => l10n.sourceActivitySync,
        'integration' => l10n.sourceIntegration,
        'body_metrics' => l10n.sourceBodyMetrics,
        _ => source.isEmpty ? l10n.sourceActivity : source,
      };
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(label),
      subtitle: Text(value, style: theme.textTheme.bodyLarge),
    );
  }
}
