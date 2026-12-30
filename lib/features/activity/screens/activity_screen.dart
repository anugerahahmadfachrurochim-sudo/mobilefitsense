import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/activity_list_tile.dart';
import 'package:mobile/common/widgets/app_asset_image.dart';
import 'package:mobile/common/widgets/app_card.dart';
import 'package:mobile/common/widgets/app_sheets.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/features/activity/controllers/activity_controller.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import 'package:mobile/features/health/screens/health_sync_screen.dart';
import '../activity_labels.dart';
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

class _ActivityScreenState extends State<ActivityScreen>
    with ReloadOnLocaleChange<ActivityScreen> {
  ActivityController? _controller;
  ActivityOverview? _overview;
  Map<String, dynamic>? _analysis;
  bool _loading = true;
  bool _error = false;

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

  ActivityController? _ensureController() {
    if (_controller != null) return _controller;
    final loader = widget.loader;
    final repository = loader == null
        ? AppBindingsScope.maybeOf(context)?.activityRepository
        : null;
    if (loader == null && repository == null) return null;
    return _controller = ActivityController(
      loader: loader,
      repository: repository,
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
      _loading = _overview == null;
      _error = false;
    });
    await controller.loadCached();
    if (!mounted) return;
    final state = controller.state;
    setState(() {
      if (state.isSuccess) {
        _overview = state.data;
        _error = false;
      } else if (state.hasError) {
        _error = true;
      }
      _loading = false;
    });
    final repo = AppBindingsScope.maybeOf(context)?.activityRepository;
    if (repo != null && widget.loader == null) {
      try {
        final analysis = await repo.getAnalysis();
        if (mounted) setState(() => _analysis = analysis);
      } catch (_) {}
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.activity,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.healthSyncSubtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: titleCase(l10n.healthSync),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HealthSyncScreen(),
                  ),
                ),
                icon: const Icon(Icons.watch_outlined),
              ),
              const SizedBox(width: 8),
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
      if (_analysis != null && (_analysis!['summary']?.toString().isNotEmpty ?? false)) ...[
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: scheme.primary, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.wellnessAiActivityTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if ((_analysis!['modelType'] ?? '').toString().isNotEmpty)
                    Text(
                      _analysis!['modelType'].toString(),
                      style: TextStyle(fontSize: 10, color: scheme.primary),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(_analysis!['summary'].toString()),
            ],
          ),
        ),
      ],
      const SizedBox(height: 20),
      Text(
        l10n.recentActivity,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      const SizedBox(height: 12),
      for (final record in overview.activities) ...[
        Dismissible(
          key: ValueKey(record.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => _confirmDelete(context, record),
          onDismissed: (_) => _delete(context, record),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          child: ActivityListTile(
            title: activityKindLabel(record.kind, l10n),
            subtitle:
                '${AppFormatters.date(record.startedAt)} • '
                '${record.durationMinutes} ${l10n.minutes}',
            value: '${record.calories.toStringAsFixed(0)} ${l10n.caloriesUnit}',
            icon: activityKindIcon(record.kind),
            onTap: () => _openDetails(record),
          ),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }

  Future<bool> _confirmDelete(
    BuildContext context,
    ActivityRecord record,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmSheet(
      context: context,
      title: record.title.isEmpty ? record.kind.name : record.title,
      message: l10n.deleteConfirm,
      confirmLabel: l10n.deleteLabel,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    return confirmed ?? false;
  }

  Future<void> _delete(BuildContext context, ActivityRecord record) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = _ensureController();
    try {
      if (controller != null) {
        await controller.deleteActivity(record.id);
        if (mounted && controller.state.isSuccess) {
          setState(() => _overview = controller.state.data);
        }
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.activityDeleted)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.deleteFailed)));
    }
    await _load();
  }
}
