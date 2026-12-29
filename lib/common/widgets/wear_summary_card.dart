import 'package:material_ui/material_ui.dart';

import '../../features/health/services/watch_summary_loader.dart';
import '../../localization/app_localizations.dart';
import '../../utils/formatters/app_formatters.dart';
import 'activity_rings.dart';

/// Apple Health / Google Fit style daily summary powered by Wear OS watch data
/// (Health Connect / Apple Health + Wear OS Data Layer).
///
/// Missing metrics render honestly as `--` without fabricated template values.
class WearSummaryCard extends StatelessWidget {
  const WearSummaryCard({
    super.key,
    required this.summary,
    this.onSyncTap,
    this.onStepsTap,
    this.onHeartRateTap,
    this.onSleepTap,
    this.onCaloriesTap,
    this.onDistanceTap,
    this.onSpo2Tap,
    this.onActiveMinutesTap,
    this.onWeightTap,
  });

  final WatchSummaryData summary;
  final VoidCallback? onSyncTap;
  final VoidCallback? onStepsTap;
  final VoidCallback? onHeartRateTap;
  final VoidCallback? onSleepTap;
  final VoidCallback? onCaloriesTap;
  final VoidCallback? onDistanceTap;
  final VoidCallback? onSpo2Tap;
  final VoidCallback? onActiveMinutesTap;
  final VoidCallback? onWeightTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final updated = summary.updatedAt;

    final activeMinutes = summary.activeMinutes ?? 0;
    final calories = summary.calories ?? 0;
    final steps = summary.steps ?? 0;

    final moveProgress = summary.activeMinuteTarget > 0
        ? (activeMinutes / summary.activeMinuteTarget).clamp(0.0, 1.0)
        : (activeMinutes > 0 ? 1.0 : 0.0);
    final caloriesProgress = summary.calorieTarget > 0
        ? (calories / summary.calorieTarget).clamp(0.0, 1.0)
        : (calories > 0 ? 1.0 : 0.0);
    final stepsProgress = summary.stepTarget > 0
        ? (steps / summary.stepTarget).clamp(0.0, 1.0)
        : (steps > 0 ? 1.0 : 0.0);

    final stepsText = summary.hasSteps
        ? AppFormatters.number(summary.steps!)
        : '--';
    final hrText = summary.hasHeartRate ? '${summary.heartRate} bpm' : '--';
    final sleepText = summary.hasSleep
        ? AppFormatters.duration(Duration(minutes: summary.sleepMinutes!))
        : '--';
    final kcalText = summary.hasCalories
        ? '${summary.calories!.round()} kcal'
        : '--';
    final distanceText = summary.hasDistance
        ? '${(summary.distanceMeters! / 1000).toStringAsFixed(2)} km'
        : '--';
    final spo2Text = summary.hasOxygen
        ? '${summary.oxygenSaturation!.round()}%'
        : '--';
    final activeText = summary.hasActiveMinutes
        ? '${summary.activeMinutes} min'
        : '--';
    final weightText = summary.hasWeight
        ? '${summary.weightKg!.toStringAsFixed(1)} kg'
        : '--';

    final statusText = summary.fromWatch
        ? (updated != null
              ? '${l10n.wearConnected} • ${AppFormatters.time(updated)}'
              : l10n.wearConnected)
        : l10n.wearNotConnected;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: scheme.primary.withValues(alpha: 0.12),
                  child: Icon(
                    Icons.watch_outlined,
                    size: 20,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.wearToday} • Wear OS',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        statusText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: summary.fromWatch
                              ? Colors.green
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onSyncTap != null)
                  TextButton.icon(
                    onPressed: onSyncTap,
                    icon: const Icon(Icons.sync, size: 16),
                    label: Text(l10n.wearSyncNow),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  ActivityRings(
                    moveProgress: moveProgress,
                    caloriesProgress: caloriesProgress,
                    stepsProgress: stepsProgress,
                    size: 86,
                    strokeWidth: 7.5,
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          summary.hasActiveMinutes
                              ? '${summary.activeMinutes}'
                              : '--',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                        if (summary.hasActiveMinutes)
                          Text(
                            'min',
                            style: TextStyle(
                              fontSize: 9,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RingStatRow(
                          color: ActivityRings.moveColor,
                          label: l10n.wearRingMove,
                          value: activeText,
                        ),
                        const SizedBox(height: 6),
                        _RingStatRow(
                          color: ActivityRings.caloriesColor,
                          label: l10n.wearRingCalories,
                          value: kcalText,
                        ),
                        const SizedBox(height: 6),
                        _RingStatRow(
                          color: ActivityRings.stepsColor,
                          label: l10n.wearRingSteps,
                          value: stepsText,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.isIndonesian
                  ? 'Sorotan dari Smartwatch'
                  : 'Smartwatch Highlights',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.directions_walk,
                    color: const Color(0xFF22C55E),
                    label: l10n.wearSteps,
                    value: stepsText,
                    onTap: onStepsTap,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.favorite,
                    color: const Color(0xFFEF4444),
                    label: l10n.wearHeartRate,
                    value: hrText,
                    onTap: onHeartRateTap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.bedtime_outlined,
                    color: const Color(0xFF8B5CF6),
                    label: l10n.wearSleep,
                    value: sleepText,
                    onTap: onSleepTap,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.local_fire_department,
                    color: const Color(0xFFFF6B2C),
                    label: l10n.wearCalories,
                    value: kcalText,
                    onTap: onCaloriesTap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.straighten,
                    color: const Color(0xFF0EA5E9),
                    label: l10n.wearDistance,
                    value: distanceText,
                    onTap: onDistanceTap,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.air,
                    color: const Color(0xFF06B6D4),
                    label: l10n.wearSpo2,
                    value: spo2Text,
                    onTap: onSpo2Tap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.timer_outlined,
                    color: const Color(0xFF2563EB),
                    label: l10n.wearActiveMinutes,
                    value: activeText,
                    onTap: onActiveMinutesTap,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _HighlightTile(
                    icon: Icons.monitor_weight_outlined,
                    color: const Color(0xFF64748B),
                    label: l10n.wearWeight,
                    value: weightText,
                    onTap: onWeightTap,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RingStatRow extends StatelessWidget {
  const _RingStatRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _HighlightTile extends StatelessWidget {
  const _HighlightTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tile = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return tile;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: tile,
      ),
    );
  }
}
