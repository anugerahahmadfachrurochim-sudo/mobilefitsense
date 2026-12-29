import 'package:material_ui/material_ui.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';

import 'health_format.dart';
import 'health_sync_screen.dart';

class HeartRateScreen extends StatelessWidget {
  const HeartRateScreen({super.key, required this.summary});

  final HealthSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.heartRateDetail))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.favorite, size: 40, color: colors.error),
                  const SizedBox(height: 12),
                  Text(
                    l10n.restingHeartRate,
                    style: TextStyle(color: colors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    bpmLabel(summary.restingHeartRate),
                    style: Theme.of(context).textTheme.displaySmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    summary.lastMeasuredAt == null
                        ? l10n.noHealthData
                        : '${l10n.lastMeasured}: ${formatHealthDate(summary.lastMeasuredAt!)}',
                    style: TextStyle(color: colors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          if (isStaleHealthData(summary)) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.schedule_outlined),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l10n.staleHealthData)),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: MetricStatCard(
                  icon: Icons.monitor_heart_outlined,
                  value: bpmLabel(summary.averageHeartRate),
                  label: l10n.bpmAverage,
                  tint: const Color(0xFFE2F4FF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricStatCard(
                  icon: Icons.arrow_downward,
                  value: bpmLabel(summary.minHeartRate),
                  label: l10n.minHeartRateLabel,
                  tint: const Color(0xFFE9FBC4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: MetricStatCard(
                  icon: Icons.arrow_upward,
                  value: bpmLabel(summary.maxHeartRate),
                  label: l10n.maxHeartRateLabel,
                  tint: const Color(0xFFFFE8D2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricStatCard(
                  icon: Icons.fact_check_outlined,
                  value: '${summary.readingsCount}',
                  label: l10n.readingsCount,
                  tint: const Color(0xFFFFE0E7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const Icon(Icons.source_outlined),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.healthSource)),
                  Flexible(
                    child: Text(
                      summary.source,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HealthSyncScreen(),
              ),
            ),
            icon: const Icon(Icons.watch_outlined),
            label: Text(titleCase(l10n.healthSync)),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.insightDisclaimer,
            style: TextStyle(color: colors.onSurfaceVariant, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
