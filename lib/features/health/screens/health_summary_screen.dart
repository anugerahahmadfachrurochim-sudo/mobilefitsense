import 'package:material_ui/material_ui.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_button.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/data/models/api_failure.dart';
import 'package:mobile/data/models/async_controller.dart';
import 'package:mobile/data/models/cached_result.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/health_alert_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/common/widgets/offline_notice.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import 'health_format.dart';
import 'heart_rate_screen.dart';
import 'log_health_measurement_screen.dart';

typedef HealthSummaryLoader = Future<HealthSummaryModel> Function();

class HealthSummaryScreen extends StatefulWidget {
  const HealthSummaryScreen({super.key, this.loader, this.cachedLoader});

  final HealthSummaryLoader? loader;

  /// Offline-first loader that reports cache and pending-write metadata.
  final CachedAsyncLoader<HealthSummaryModel>? cachedLoader;

  @override
  State<HealthSummaryScreen> createState() => _HealthSummaryScreenState();
}

class _HealthSummaryScreenState extends State<HealthSummaryScreen>
    with ReloadOnLocaleChange<HealthSummaryScreen> {
  HealthSummaryModel? _summary;
  bool _loading = true;
  bool _error = false;
  bool _fromCache = false;
  DateTime? _savedAt;
  int _pendingWrites = 0;
  CachedAsyncLoader<HealthSummaryModel>? _resolvedCachedLoader;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bindings = AppBindingsScope.maybeOf(context);
    _resolvedCachedLoader =
        widget.cachedLoader ??
        (widget.loader == null ? bindings?.healthApi.getSummaryCached : null);
    if (!shouldReloadForLocale(context)) return;
    _load();
  }

  Future<void> _load() async {
    final loader = widget.loader;
    final cachedLoader = _resolvedCachedLoader;
    if (loader == null && cachedLoader == null) {
      setState(() {
        _loading = false;
        _error = true;
      });
      return;
    }
    setState(() {
      _loading = _summary == null;
      _error = false;
    });
    try {
      final result = loader != null
          ? CachedResult(data: await loader())
          : await cachedLoader!();
      if (!mounted) return;
      setState(() {
        _summary = result.data;
        _fromCache = result.fromCache;
        _savedAt = result.savedAt;
        _pendingWrites = result.pendingWrites;
        _loading = false;
      });
    } on ApiFailure {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  Future<void> _openLogMeasurement() async {
    final bindings = AppBindingsScope.maybeOf(context);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LogHealthMeasurementScreen(
          submitter: bindings?.healthApi.submitMeasurement,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleCase(l10n.healthSummary))),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          FitSenseLoadingSkeleton(height: 120, radius: 24),
          SizedBox(height: 16),
          FitSenseLoadingSkeleton(height: 90, radius: 24),
          SizedBox(height: 16),
          FitSenseLoadingSkeleton(height: 90, radius: 24),
        ],
      );
    }
    if (_error) {
      return FitSenseErrorState(
        title: l10n.loadFailedTitle,
        message: l10n.loadFailedMessage,
        retryLabel: l10n.retry,
        onRetry: _load,
      );
    }
    final summary = _summary!;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        children: [
          if (_fromCache || _pendingWrites > 0) ...[
            FitSenseOfflineNotice(
              fromCache: _fromCache,
              savedAt: _savedAt,
              pendingWrites: _pendingWrites,
              staleLabel: l10n.staleHealthData,
            ),
            const SizedBox(height: 16),
          ],
          if (summary.readingsCount == 0)
            FitSenseEmptyState(
              title: l10n.noHealthData,
              message: l10n.noHealthDataMessage,
              actionLabel: l10n.addMeasurement,
              onAction: _openLogMeasurement,
              icon: Icons.favorite_border,
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: MetricStatCard(
                    icon: Icons.favorite,
                    value: bpmLabel(summary.restingHeartRate),
                    label: l10n.restingHeartRate,
                    tint: const Color(0xFFFFE0E7),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricStatCard(
                    icon: Icons.monitor_heart_outlined,
                    value: bpmLabel(summary.averageHeartRate),
                    label: l10n.bpmAverage,
                    tint: const Color(0xFFE2F4FF),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: MetricStatCard(
                    icon: Icons.arrow_downward,
                    value: bpmLabel(summary.minHeartRate),
                    label: l10n.minHeartRateLabel,
                    tint: const Color(0xFFE9FBC4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricStatCard(
                    icon: Icons.arrow_upward,
                    value: bpmLabel(summary.maxHeartRate),
                    label: l10n.maxHeartRateLabel,
                    tint: const Color(0xFFFFE8D2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _InfoRow(
                      label: l10n.readingsCount,
                      value: '${summary.readingsCount}',
                    ),
                    const Divider(height: 24),
                    _InfoRow(label: l10n.healthSource, value: summary.source),
                    const Divider(height: 24),
                    _InfoRow(
                      label: l10n.lastMeasured,
                      value: summary.lastMeasuredAt == null
                          ? '--'
                          : formatHealthDate(summary.lastMeasuredAt!),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              label: l10n.viewHeartRate,
              icon: Icons.favorite_border,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HeartRateScreen(summary: summary),
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: l10n.addMeasurement,
              type: AppButtonType.secondary,
              icon: Icons.add,
              onPressed: _openLogMeasurement,
            ),
          ],
          const SizedBox(height: 28),
          Text(
            l10n.healthAlerts,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          if (summary.alerts.isEmpty)
            FitSenseEmptyState(
              title: l10n.noHealthAlerts,
              message: l10n.noHealthAlertsMessage,
              icon: Icons.verified_outlined,
            )
          else
            ...summary.alerts.map(
              (alert) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: HealthAlertCard(alert: alert),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
