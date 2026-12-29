import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/activity_list_tile.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/intelligence_metadata_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/progress_ring.dart';
import 'package:mobile/common/widgets/wear_summary_card.dart';
import 'package:mobile/features/progress/controllers/progress_controller.dart';
import 'package:mobile/features/activity/activity_labels.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/activity/screens/activity_detail_screen.dart';
import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/body_metrics/screens/body_metrics_screen.dart';
import 'package:mobile/features/health/screens/health_summary_screen.dart';
import 'package:mobile/features/health/screens/health_sync_screen.dart';
import 'package:mobile/features/progress/models/progress_models.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';
import 'package:mobile/features/health/services/watch_summary_loader.dart';

/// Progress tab backed by the real progress overview from the backend:
/// aggregates, the underlying activity records, and the ML prediction for the
/// period.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key, this.loader});

  /// Optional loader for tests; production resolves the repository from
  /// [AppBindingsScope].
  final Future<ProgressOverview> Function()? loader;

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with ReloadOnLocaleChange<ProgressScreen> {
  ProgressController? _controller;
  ProgressOverview? _overview;
  WatchSummaryData? _watchSummary;
  bool _loading = true;
  bool _error = false;
  String? _selectedDay;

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

  ProgressController? _ensureController(AppBindings? bindings) {
    if (_controller != null) return _controller;
    final loader = widget.loader;
    if (loader == null && bindings == null) return null;
    return _controller = ProgressController(
      loader: loader,
      repository: loader == null ? bindings?.progressRepository : null,
    );
  }

  Future<void> _load() async {
    final bindings = AppBindingsScope.maybeOf(context);
    final controller = _ensureController(bindings);
    if (controller == null) {
      setState(() {
        _loading = false;
        _error = true;
      });
      return;
    }
    setState(() {
      _loading = _overview == null;
      _error = false;
    });
    await controller.loadCached();
    WatchSummaryData? watch;
    if (bindings != null) {
      try {
        watch = await loadWatchSummary(bindings: bindings);
      } catch (_) {
        // Watch summary is optional.
      }
    }
    if (!mounted) return;
    final state = controller.state;
    setState(() {
      if (state.isSuccess) {
        _overview = state.data;
        _error = false;
      } else if (state.hasError) {
        _error = true;
      }
      _watchSummary = watch ?? _watchSummary;
      _loading = false;
    });
  }

  Future<void> _openActivity(ActivityRecord record) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActivityDetailScreen(record: record),
      ),
    );
  }

  static String _dateKey(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
        children: [
          Text(
            l10n.progressSummary,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.keepGoing,
            style: TextStyle(
              color: scheme.onSurfaceVariant,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          ..._body(context, l10n),
        ],
      ),
    );
  }

  List<Widget> _body(BuildContext context, AppLocalizations l10n) {
    if (_loading) {
      return const [
        FitSenseLoadingSkeleton(height: 140, radius: 24),
        SizedBox(height: 16),
        FitSenseLoadingSkeleton(height: 190, radius: 24),
        SizedBox(height: 16),
        FitSenseLoadingSkeleton(height: 92, radius: 24),
      ];
    }
    if (_error) {
      return [
        FitSenseErrorState(
          title: l10n.progressSummary,
          message: l10n.loadFailedMessage,
          retryLabel: l10n.retry,
          onRetry: _load,
        ),
      ];
    }
    final overview = _overview ?? const ProgressOverview();
    final consistency = overview.consistencyPercent.clamp(0, 100);
    final maxMinutes = overview.days.fold<int>(
      0,
      (max, day) => day.activeMinutes > max ? day.activeMinutes : max,
    );
    final sessions = _selectedDay == null
        ? overview.activities
        : overview.activities
              .where((record) => _dateKey(record.startedAt) == _selectedDay)
              .toList(growable: false);

    final watch = _watchSummary;
    final watchCard = (watch != null && !watch.isEmpty)
        ? WearSummaryCard(
            summary: watch,
            onSyncTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const HealthSyncScreen()),
            ),
            onStepsTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ActivityScreen()),
            ),
            onHeartRateTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HealthSummaryScreen(),
              ),
            ),
            onSleepTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HealthSummaryScreen(),
              ),
            ),
            onCaloriesTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ActivityScreen()),
            ),
            onDistanceTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ActivityScreen()),
            ),
            onSpo2Tap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const HealthSummaryScreen(),
              ),
            ),
            onActiveMinutesTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ActivityScreen()),
            ),
            onWeightTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const BodyMetricsScreen(),
              ),
            ),
          )
        : null;

    if (overview.activities.isEmpty && overview.completedWorkouts == 0) {
      return [
        if (watchCard != null) ...[
          watchCard,
          const SizedBox(height: 16),
        ],
        FitSenseEmptyState(
          icon: Icons.insights_outlined,
          title: l10n.progressSummary,
          message: l10n.noActivity,
        ),
      ];
    }

    final predictions = _predictionChips(overview, l10n);
    return [
      if (watchCard != null) ...[
        watchCard,
        const SizedBox(height: 16),
      ],
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              ProgressRing(
                value: consistency / 100,
                centerLabel: '$consistency%',
                caption: l10n.goal,
                size: 104,
                strokeWidth: 10,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(l10n.keepGoing, style: const TextStyle(height: 1.4)),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.thisWeek,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              if (maxMinutes == 0)
                Text(
                  l10n.noActivity,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final day in overview.days)
                      _ProgressBar(
                        label: _dayLabel(day.date, l10n),
                        minutes: day.activeMinutes,
                        value: day.activeMinutes / maxMinutes,
                        selected: _selectedDay == _dateKey(day.date),
                        onTap: day.activeMinutes == 0
                            ? null
                            : () => setState(() {
                                final key = _dateKey(day.date);
                                _selectedDay = _selectedDay == key ? null : key;
                              }),
                      ),
                  ],
                ),
              if (_selectedDay != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _selectedDay = null),
                    icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                    label: Text(l10n.showAll),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _SummaryCard(
              value: '${overview.activeMinutes}',
              label: l10n.activeMinutesLabel,
              icon: Icons.timer_outlined,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryCard(
              value: '${overview.totalSessions}',
              label: l10n.sessions,
              icon: Icons.directions_run,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: _SummaryCard(
              value: overview.caloriesBurned.toStringAsFixed(0),
              label: l10n.calories,
              icon: Icons.local_fire_department_outlined,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryCard(
              value: '${overview.activeDays}',
              label: l10n.activeDays,
              icon: Icons.calendar_today_outlined,
            ),
          ),
        ],
      ),
      if (overview.averageHeartRate != null) ...[
        const SizedBox(height: 12),
        _SummaryCard(
          value: '${overview.averageHeartRate}',
          label: l10n.averageHeartRate,
          icon: Icons.favorite_outline,
        ),
      ],
      if (overview.intelligence != null) ...[
        const SizedBox(height: 20),
        Text(
          l10n.mlPrediction,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        IntelligenceMetadataCard(intelligence: overview.intelligence!),
        ?predictions,
      ],
      const SizedBox(height: 20),
      Text(
        l10n.recentActivity,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 12),
      if (sessions.isEmpty)
        FitSenseEmptyState(
          icon: Icons.directions_run_outlined,
          title: l10n.recentActivity,
          message: l10n.noActivity,
        )
      else
        for (final record in sessions) ...[
          ActivityListTile(
            title: activityKindLabel(record.kind, l10n),
            subtitle:
                '${AppFormatters.date(record.startedAt)} • '
                '${record.durationMinutes} ${l10n.minutes}',
            value: '${record.calories.toStringAsFixed(0)} ${l10n.kcalUnit}',
            icon: activityKindIcon(record.kind),
            onTap: () => _openActivity(record),
          ),
          const SizedBox(height: 12),
        ],
    ];
  }

  /// Chips for the trained-model predictions when the ML service served them.
  Widget? _predictionChips(ProgressOverview overview, AppLocalizations l10n) {
    final predictions = overview.intelligence?.models['predictions'];
    if (predictions is! Map<String, dynamic>) return null;
    final chips = <Widget>[];
    final intensity = predictions['intensity'];
    if (intensity is Map && intensity['label'] is String) {
      chips.add(
        Chip(label: Text('${l10n.mlIntensity}: ${intensity['label']}')),
      );
    }
    final calories = predictions['calories'];
    if (calories is Map && calories['value'] is num) {
      chips.add(
        Chip(
          label: Text(
            '${l10n.calories}: '
            '${(calories['value'] as num).round()} ${l10n.kcalUnit}',
          ),
        ),
      );
    }
    final fitness = predictions['fitness'];
    if (fitness is Map && fitness['value'] is num) {
      chips.add(
        Chip(
          label: Text(
            '${l10n.mlScore}: ${(fitness['value'] as num).round()}',
          ),
        ),
      );
    }
    if (chips.isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(spacing: 8, runSpacing: 8, children: chips),
    );
  }

  static String _dayLabel(DateTime date, AppLocalizations l10n) {
    final index = date.weekday - 1;
    const en = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const id = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
    return (l10n.isIndonesian ? id : en)[index.clamp(0, 6)];
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.label,
    required this.minutes,
    required this.value,
    required this.selected,
    this.onTap,
  });

  final String label;
  final int minutes;
  final double value;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasData = minutes > 0;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: hasData ? 24 + 92 * value.clamp(0, 1) : 14,
            decoration: BoxDecoration(
              color: hasData
                  ? (selected
                        ? scheme.primary
                        : scheme.primary.withValues(alpha: 0.65))
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: selected
                  ? Border.all(color: scheme.onSurface, width: 1.5)
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(
            '$minutes',
            style: TextStyle(
              fontSize: 10,
              fontWeight: hasData ? FontWeight.w600 : FontWeight.w400,
              color: hasData ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 14),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(label, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
