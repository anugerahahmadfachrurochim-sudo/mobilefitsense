import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/features/activity/activity_labels.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';

import 'models/body_metric_models.dart';

/// Full details of one body-metric entry, shared by its screen and history.
EntityDetailScreen bodyMetricDetail(
  BodyMetric metric,
  AppLocalizations l10n, {
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
  return EntityDetailScreen(
    title: l10n.bodyMetrics,
    sections: [
      DetailSection(
        title: l10n.bodyMetrics,
        items: [
          if (metric.weightKg != null)
            DetailItem(
              label: l10n.weightKg,
              value: '${metric.weightKg!.toStringAsFixed(1)} kg',
              icon: Icons.monitor_weight_outlined,
            ),
          if (metric.bodyFatPercent != null)
            DetailItem(
              label: l10n.bodyFatPercent,
              value: '${metric.bodyFatPercent!.toStringAsFixed(1)} %',
            ),
          if (metric.muscleMassKg != null)
            DetailItem(
              label: l10n.muscleMassKg,
              value: '${metric.muscleMassKg!.toStringAsFixed(1)} kg',
            ),
          if (metric.waistCm != null)
            DetailItem(
              label: l10n.waistCm,
              value: '${metric.waistCm!.toStringAsFixed(1)} cm',
            ),
          DetailItem(
            label: l10n.lastMeasured,
            value: AppFormatters.dateTime(metric.measuredAt),
            icon: Icons.event_outlined,
          ),
          DetailItem(
            label: l10n.dataSource,
            value: activitySourceLabel(metric.source, l10n),
            icon: Icons.cloud_outlined,
          ),
          DetailItem(
            label: l10n.activityRecordId,
            value: metric.id,
            icon: Icons.fingerprint,
          ),
        ],
      ),
    ],
    footer: onEdit == null && onDelete == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                if (onEdit != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(l10n.editBodyMetric),
                    ),
                  ),
                if (onEdit != null && onDelete != null) const SizedBox(width: 12),
                if (onDelete != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.deleteLabel),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ),
              ],
            ),
          ),
  );
}
