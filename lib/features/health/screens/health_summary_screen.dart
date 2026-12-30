import 'package:material_ui/material_ui.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_card.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/health_alert_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/common/widgets/offline_notice.dart';
import 'package:mobile/common/widgets/wear_summary_card.dart';
import 'package:mobile/data/models/async_controller.dart';
import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/body_metrics/screens/body_metrics_screen.dart';
import 'package:mobile/features/health/controllers/health_controller.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/health/services/watch_summary_loader.dart';
import 'package:mobile/features/nutrition/screens/nutrition_screen.dart';
import 'package:mobile/features/mindfulness/screens/calm_screen.dart';
import 'package:mobile/features/sleep/screens/sleep_screen.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import 'health_alerts_screen.dart';
import 'health_format.dart';
import 'health_sync_screen.dart';
import 'heart_rate_screen.dart';
import 'log_health_measurement_screen.dart';

typedef HealthSummaryLoader = Future<HealthSummaryModel> Function();

/// Apple Health "Browse" / Google Fit "Browse" style hub.
/// Groups health data into categories (Vitals, Activity, Body, Nutrition)
/// and surfaces highlights/alerts — matching the mental model of Health & Fit.
class HealthSummaryScreen extends StatefulWidget {
  const HealthSummaryScreen({
    super.key,
    this.loader,
    this.cachedLoader,
    this.watchSummaryLoader,
  });

  final HealthSummaryLoader? loader;

  /// Offline-first loader that reports cache and pending-write metadata.
  final CachedAsyncLoader<HealthSummaryModel>? cachedLoader;

  /// Optional Wear OS smartwatch summary loader for tests.
  final Future<WatchSummaryData> Function()? watchSummaryLoader;

  @override
  State<HealthSummaryScreen> createState() => _HealthSummaryScreenState();
}

class _HealthSummaryScreenState extends State<HealthSummaryScreen>
    with ReloadOnLocaleChange<HealthSummaryScreen> {
  HealthController? _controller;
  HealthSummaryModel? _summary;
  WatchSummaryData? _watchSummary;
  bool _loading = true;
  bool _error = false;
  bool _fromCache = false;
  DateTime? _savedAt;
  int _pendingWrites = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!shouldReloadForLocale(context)) return;
    _load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  HealthController? _ensureController() {
    if (_controller != null) return _controller;
    final bindings = AppBindingsScope.maybeOf(context);
    final loader = widget.loader;
    final cachedLoader =
        widget.cachedLoader ??
        (loader == null ? bindings?.healthApi.getSummaryCached : null);
    if (loader == null && cachedLoader == null) return null;
    return _controller = HealthController(
      api: bindings?.healthApi,
      summaryLoader: loader,
      summaryCachedLoader: cachedLoader,
    );
  }

  Future<void> _load() async {
    final controller = _ensureController();
    if (controller == null) {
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
    final bindings = AppBindingsScope.maybeOf(context);
    await controller.loadSummary();
    WatchSummaryData? watch;
    if (widget.watchSummaryLoader != null) {
      try {
        watch = await widget.watchSummaryLoader!.call();
      } catch (_) {
        watch = null;
      }
    } else if (bindings != null) {
      try {
        watch = await loadWatchSummary(bindings: bindings);
      } catch (_) {
        watch = null;
      }
    }
    if (!mounted) return;
    final state = controller.summaryState;
    setState(() {
      if (state.isSuccess && state.data != null) {
        _summary = state.data;
        _fromCache = state.fromCache;
        _savedAt = state.savedAt;
        _pendingWrites = state.pendingWrites;
        _error = false;
      } else if (state.hasError) {
        _error = true;
      }
      _watchSummary = watch ?? _watchSummary;
      _loading = false;
    });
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

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(titleCase(l10n.healthMenu)),
        actions: [
          IconButton(
            tooltip: titleCase(l10n.healthSync),
            icon: const Icon(Icons.watch_outlined),
            onPressed: () => _open(const HealthSyncScreen()),
          ),
          IconButton(
            tooltip: l10n.addMeasurement,
            icon: const Icon(Icons.add),
            onPressed: _openLogMeasurement,
          ),
        ],
      ),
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
    final scheme = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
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

          if (_watchSummary != null) ...[
            WearSummaryCard(
              summary: _watchSummary!,
              onSyncTap: () => _open(const HealthSyncScreen()),
              onStepsTap: () => _open(const ActivityScreen()),
              onHeartRateTap: () => _open(HeartRateScreen(summary: summary)),
              onCaloriesTap: () => _open(const ActivityScreen()),
              onDistanceTap: () => _open(const ActivityScreen()),
              onActiveMinutesTap: () => _open(const ActivityScreen()),
              onWeightTap: () => _open(const BodyMetricsScreen()),
            ),
            const SizedBox(height: 20),
          ],

          // --- Highlights (Apple Health style) ---
          Text(
            titleCase(l10n.healthSummary),
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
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
          ],

          const SizedBox(height: 24),
          // --- Browse categories (Apple Health / Google Fit Browse) ---
          Text(
            titleCase(l10n.healthMenu),
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _BrowseTile(
                  icon: Icons.favorite,
                  color: const Color(0xFFE5484D),
                  title: l10n.heartRateDetail,
                  subtitle: summary.readingsCount == 0
                      ? l10n.noHealthData
                      : '${bpmLabel(summary.averageHeartRate)} ${l10n.bpmAverage}',
                  onTap: () => _open(HeartRateScreen(summary: summary)),
                ),
                const Divider(height: 1),
                _BrowseTile(
                  icon: Icons.directions_run,
                  color: const Color(0xFF0D9488),
                  title: l10n.activity,
                  subtitle: l10n.activeMinutes,
                  onTap: () => _open(const ActivityScreen()),
                ),
                const Divider(height: 1),
                _BrowseTile(
                  icon: Icons.accessibility_new,
                  color: const Color(0xFF2563EB),
                  title: l10n.bodyMetrics,
                  subtitle: l10n.latestWeight,
                  onTap: () => _open(const BodyMetricsScreen()),
                ),
                const Divider(height: 1),
                _BrowseTile(
                  icon: Icons.restaurant_outlined,
                  color: const Color(0xFF16A34A),
                  title: l10n.nutrition,
                  subtitle: l10n.wellnessNutritionMfpSubtitle,
                  onTap: () => _open(const NutritionScreen()),
                ),
                const Divider(height: 1),
                _BrowseTile(
                  icon: Icons.bedtime_outlined,
                  color: const Color(0xFF4F46E5),
                  title: l10n.wellnessSleepTitle,
                  subtitle: l10n.wellnessSleepSubtitle,
                  onTap: () => _open(const SleepScreen()),
                ),
                const Divider(height: 1),
                _BrowseTile(
                  icon: Icons.self_improvement_outlined,
                  color: const Color(0xFF0D9488),
                  title: l10n.wellnessCalmTitle,
                  subtitle: l10n.wellnessCalmSubtitle,
                  onTap: () => _open(const CalmScreen()),
                ),
                const Divider(height: 1),
                _BrowseTile(
                  icon: Icons.watch_outlined,
                  color: const Color(0xFF0EA5E9),
                  title: l10n.healthSync,
                  subtitle: l10n.healthSyncSubtitle,
                  onTap: () => _open(const HealthSyncScreen()),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          // --- Latest reading meta ---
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

          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.healthAlerts,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () =>
                    _open(HealthAlertsScreen(alerts: summary.alerts)),
                child: Text(l10n.seeAll),
              ),
            ],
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

          const SizedBox(height: 8),
          Text(
            l10n.insightDisclaimer,
            style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _BrowseTile extends StatelessWidget {
  const _BrowseTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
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
