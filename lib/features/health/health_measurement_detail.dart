import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/features/activity/activity_labels.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';

import 'models/health_model.dart';

String healthMetricLabel(String metric, AppLocalizations l10n) =>
    switch (metric) {
      'heart_rate' => l10n.heartRate,
      'resting_heart_rate' => l10n.historyMetricRestingHeartRate,
      'weight' => l10n.historyMetricWeight,
      'sleep_minutes' => l10n.historySleep,
      _ => metric.replaceAll('_', ' '),
    };

String healthMeasurementValue(
  HealthMeasurementModel measurement,
  AppLocalizations l10n,
) {
  if (measurement.metric == 'sleep_minutes') {
    return '${(measurement.value / 60).toStringAsFixed(1)} h';
  }
  final unit = measurement.unit == 'bpm' ? l10n.bpmUnit : measurement.unit;
  final value = measurement.value == measurement.value.roundToDouble()
      ? measurement.value.toStringAsFixed(0)
      : measurement.value.toStringAsFixed(1);
  return '$value $unit'.trim();
}

/// Full details of one stored health measurement.
EntityDetailScreen healthMeasurementDetail(
  HealthMeasurementModel measurement,
  AppLocalizations l10n,
) {
  return EntityDetailScreen(
    title: healthMetricLabel(measurement.metric, l10n),
    sections: [
      DetailSection(
        title: l10n.historyTabHealth,
        items: [
          DetailItem(
            label: l10n.historyValue,
            value: healthMeasurementValue(measurement, l10n),
            icon: Icons.speed,
            emphasized: true,
          ),
          DetailItem(
            label: l10n.activityType,
            value: healthMetricLabel(measurement.metric, l10n),
            icon: Icons.category_outlined,
          ),
          DetailItem(
            label: l10n.dataSource,
            value: activitySourceLabel(measurement.source, l10n),
            icon: Icons.cloud_outlined,
          ),
          DetailItem(
            label: l10n.date,
            value: AppFormatters.dateTime(measurement.recordedAt),
            icon: Icons.event_outlined,
          ),
          DetailItem(
            label: l10n.activityRecordId,
            value: measurement.id,
            icon: Icons.fingerprint,
          ),
        ],
      ),
    ],
  );
}
