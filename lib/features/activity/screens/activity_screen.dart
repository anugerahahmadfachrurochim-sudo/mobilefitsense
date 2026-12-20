import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/activity_list_tile.dart';
import 'package:mobile/common/widgets/app_asset_image.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/data/repositories/activity_repository.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';

import 'activity_detail_screen.dart';
import 'log_activity_screen.dart';
import 'live_activity_screen.dart';

/// Activity tab backed by the real activity overview: totals plus the
/// signed-in user's logged activities, with loading, error, and empty states.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key, this.loader});

  /// Optional overview loader for tests; production resolves the repository
  /// from [AppBindingsScope].
  final Future<ActivityOverview> Function()? loader;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  ActivityOverview? _overview;
  bool _loading = true;
  bool _error = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    final loader = widget.loader;
    final ActivityRepository? repository = loader == null
        ? AppBindingsScope.maybeOf(context)?.activityRepository
        : null;
    if (loader == null && repository == null) {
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
    try {
      final overview = loader != null
          ? await loader()
          : (await repository!.getOverviewCached()).data;
      if (!mounted) return;
      setState(() {
        _overview = overview;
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

  Future<void> _openLogActivity() async {
    final logged = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const LogActivityScreen()),
    );
    if (logged == true && mounted) await _load();
  }

  Future<void> _openLiveActivity() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const LiveActivityScreen()),
    );
    if (saved == true && mounted) await _load();
  }

  Future<void> _openDetails(ActivityRecord record) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActivityDetailScreen(record: record),
      ),
    );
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
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.activity,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              IconButton.filledTonal(
                tooltip: l10n.addActivity,
                onPressed: _openLogActivity,
                icon: const Icon(Icons.add),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: l10n.startWorkout,
                onPressed: _openLiveActivity,
                icon: const Icon(Icons.play_arrow),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            width: double.infinity,
            child: AppPhoto('assets/images/photos/running.jpg', radius: 24),
          ),
          const SizedBox(height: 20),
          ..._body(context, l10n, scheme),
        ],
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    if (_loading) {
      return const [
        FitSenseLoadingSkeleton(height: 92, radius: 24),
        SizedBox(height: 12),
        FitSenseLoadingSkeleton(height: 92, radius: 24),
        SizedBox(height: 12),
        FitSenseLoadingSkeleton(height: 92, radius: 24),
      ];
    }
    if (_error) {
      return [
        FitSenseErrorState(
          title: l10n.activity,
          message: l10n.loadFailedMessage,
          retryLabel: l10n.retry,
          onRetry: _load,
        ),
      ];
    }
    final overview = _overview ?? const ActivityOverview();
    if (overview.activities.isEmpty) {
      return [
        FitSenseEmptyState(
          icon: Icons.directions_run_outlined,
          title: l10n.recentActivity,
          message: l10n.noActivity,
          actionLabel: l10n.addActivity,
          onAction: _openLogActivity,
        ),
      ];
    }
    return [
      Row(
        children: [
          Expanded(
            child: MetricStatCard(
              icon: Icons.timer_outlined,
              value: '${overview.totalMinutes}',
              label: l10n.activeMinutes,
              tint: const Color(0xFFE2F4FF),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MetricStatCard(
              icon: Icons.local_fire_department_outlined,
              value: overview.calories.toStringAsFixed(0),
              label: l10n.kcalBurned,
              tint: const Color(0xFFFFE8D2),
            ),
          ),
        ],
      ),
      const SizedBox(height: 20),
      Text(
        l10n.recentActivity,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      const SizedBox(height: 12),
      for (final record in overview.activities) ...[
        ActivityListTile(
          title: record.title.isEmpty ? record.kind.name : record.title,
          subtitle:
              '${AppFormatters.date(record.startedAt)} • '
              '${record.durationMinutes} ${l10n.minutes}',
          value: '${record.calories.toStringAsFixed(0)} kcal',
          icon: _iconFor(record.kind),
          onTap: () => _openDetails(record),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }

  static IconData _iconFor(ActivityKind kind) => switch (kind) {
    ActivityKind.walking ||
    ActivityKind.outdoorWalking => Icons.directions_walk,
    ActivityKind.jogging ||
    ActivityKind.running ||
    ActivityKind.outdoorRunning => Icons.directions_run,
    ActivityKind.cycling => Icons.directions_bike,
    ActivityKind.fitness ||
    ActivityKind.gym ||
    ActivityKind.strength => Icons.fitness_center,
    ActivityKind.homeWorkout || ActivityKind.workout => Icons.sports_gymnastics,
    ActivityKind.swimming => Icons.pool,
    ActivityKind.yoga => Icons.self_improvement,
    ActivityKind.other => Icons.bolt_outlined,
  };
}
