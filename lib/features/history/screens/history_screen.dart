import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/activity_list_tile.dart';
import 'package:mobile/common/widgets/app_expansion_tile.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/features/activity/activity_labels.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/activity/screens/activity_detail_screen.dart';
import 'package:mobile/features/body_metrics/body_metric_detail.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';
import 'package:mobile/features/goals/goal_snapshot_detail.dart';
import 'package:mobile/features/goals/models/goal_models.dart';
import 'package:mobile/features/health/health_measurement_detail.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/health_intelligence/models/health_intelligence_models.dart';
import 'package:mobile/features/health_intelligence/symptom_detail.dart';
import 'package:mobile/features/insights/screens/insights_screen.dart';
import 'package:mobile/features/notifications/screens/notifications_screen.dart';
import 'package:mobile/features/nutrition/models/nutrition_models.dart';
import 'package:mobile/features/nutrition/nutrition_detail.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/features/workout/workout_session_detail.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

/// One place for every recorded history: activities, health measurements,
/// workout sessions, nutrition, body metrics, symptom reports, and goal
/// snapshots. Every list is loaded from backendfitsense.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    final sections = _sections(context, l10n, bindings);
    return DefaultTabController(
      length: sections.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(titleCase(l10n.history)),
          actions: [
            IconButton(
              tooltip: l10n.notifications,
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.personalInsights,
              icon: const Icon(Icons.auto_awesome_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const InsightsScreen()),
              ),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: [for (final section in sections) section.tab],
          ),
        ),
        body: TabBarView(
          children: [for (final section in sections) section.body],
        ),
      ),
    );
  }

  static List<_HistorySection> _sections(
    BuildContext context,
    AppLocalizations l10n,
    AppBindings? bindings,
  ) {
    return [
      _HistorySection(
        tab: Tab(text: l10n.activity),
        body: _HistoryTab<ActivityRecord>(
          load: () => _load<ActivityRecord>(
            bindings,
            (b) async => (await b.activityRepository.getOverview()).activities,
          ),
          emptyIcon: Icons.directions_run_outlined,
          emptyTitle: l10n.recentActivity,
          itemBuilder: (context, record) => ActivityListTile(
            title: activityKindLabel(record.kind, l10n),
            subtitle:
                '${AppFormatters.date(record.startedAt)} • '
                '${record.durationMinutes} ${l10n.minutes}',
            value: '${record.calories.toStringAsFixed(0)} ${l10n.kcalUnit}',
            icon: activityKindIcon(record.kind),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ActivityDetailScreen(record: record),
              ),
            ),
          ),
        ),
      ),
      _HistorySection(
        tab: Tab(text: l10n.historyTabHealth),
        body: _HistoryTab<HealthMeasurementModel>(
          load: () => _load<HealthMeasurementModel>(
            bindings,
            (b) => b.healthApi.getMeasurements(limit: 100),
          ),
          emptyIcon: Icons.monitor_heart_outlined,
          emptyTitle: l10n.historyTabHealth,
          itemBuilder: (context, item) => _MeasurementTile(measurement: item),
        ),
      ),
      _HistorySection(
        tab: Tab(text: l10n.workoutsTitle),
        body: _HistoryTab<WorkoutSessionModel>(
          load: () => _load<WorkoutSessionModel>(
            bindings,
            (b) => b.workoutRepository.getSessions(),
          ),
          emptyIcon: Icons.fitness_center_outlined,
          emptyTitle: l10n.workoutsTitle,
          itemBuilder: (context, item) => _WorkoutSessionTile(session: item),
        ),
      ),
      _HistorySection(
        tab: Tab(text: l10n.nutrition),
        body: _HistoryTab<NutritionEntry>(
          load: () => _load<NutritionEntry>(
            bindings,
            (b) => b.nutritionRepository.getHistory(limit: 200),
          ),
          emptyIcon: Icons.restaurant_outlined,
          emptyTitle: l10n.nutrition,
          itemBuilder: (context, item) => _NutritionTile(entry: item),
        ),
      ),
      _HistorySection(
        tab: Tab(text: l10n.historyTabBody),
        body: _HistoryTab<BodyMetric>(
          load: () => _load<BodyMetric>(
            bindings,
            (b) => b.bodyMetricsRepository.list(),
          ),
          emptyIcon: Icons.monitor_weight_outlined,
          emptyTitle: l10n.bodyMetrics,
          itemBuilder: (context, item) => _BodyMetricTile(metric: item),
        ),
      ),
      _HistorySection(
        tab: Tab(text: l10n.historyTabSymptoms),
        body: _HistoryTab<SymptomCheckResult>(
          load: () => _load<SymptomCheckResult>(
            bindings,
            (b) => b.healthIntelligenceRepository.getHistory(),
          ),
          emptyIcon: Icons.medical_information_outlined,
          emptyTitle: l10n.historyTabSymptoms,
          itemBuilder: (context, item) => _SymptomHistoryTile(result: item),
        ),
      ),
      _HistorySection(
        tab: Tab(text: l10n.historyTabGoals),
        body: _HistoryTab<FitnessGoals>(
          load: () => _load<FitnessGoals>(
            bindings,
            (b) => b.goalsRepository.getHistory(),
          ),
          emptyIcon: Icons.flag_outlined,
          emptyTitle: l10n.historyTabGoals,
          itemBuilder: (context, item) => _GoalSnapshotTile(goals: item),
        ),
      ),
    ];
  }

  static Future<List<T>> _load<T>(
    AppBindings? bindings,
    Future<List<T>> Function(AppBindings bindings) fetch,
  ) async {
    if (bindings == null) return <T>[];
    return fetch(bindings);
  }
}

class _HistorySection {
  const _HistorySection({required this.tab, required this.body});

  final Tab tab;
  final Widget body;
}

/// Lazily loads one history list, keeps it alive across tab switches, and
/// reloads it when the UI language changes.
class _HistoryTab<T> extends StatefulWidget {
  const _HistoryTab({
    required this.load,
    required this.itemBuilder,
    required this.emptyIcon,
    required this.emptyTitle,
  });

  final Future<List<T>> Function() load;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final IconData emptyIcon;
  final String emptyTitle;

  @override
  State<_HistoryTab<T>> createState() => _HistoryTabState<T>();
}

class _HistoryTabState<T> extends State<_HistoryTab<T>>
    with AutomaticKeepAliveClientMixin, ReloadOnLocaleChange<_HistoryTab<T>> {
  List<T>? _items;
  bool _loading = true;
  bool _error = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!shouldReloadForLocale(context)) return;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = _items == null;
      _error = false;
    });
    try {
      final items = await widget.load();
      if (!mounted) return;
      setState(() {
        _items = items;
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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          FitSenseLoadingSkeleton(height: 64),
          SizedBox(height: 10),
          FitSenseLoadingSkeleton(height: 64),
          SizedBox(height: 10),
          FitSenseLoadingSkeleton(height: 64),
        ],
      );
    }
    if (_error) {
      return FitSenseErrorState(
        title: widget.emptyTitle,
        message: l10n.loadFailedMessage,
        retryLabel: l10n.retry,
        onRetry: _load,
      );
    }
    final items = _items ?? <T>[];
    if (items.isEmpty) {
      return FitSenseEmptyState(
        icon: widget.emptyIcon,
        title: widget.emptyTitle,
        message: l10n.historyEmptyMessage,
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        // Keep the last card clear of the system gesture bar.
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) =>
            widget.itemBuilder(context, items[index]),
      ),
    );
  }
}

class _MeasurementTile extends StatelessWidget {
  const _MeasurementTile({required this.measurement});

  final HealthMeasurementModel measurement;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.monitor_heart_outlined)),
        title: Text(healthMetricLabel(measurement.metric, l10n)),
        subtitle: Text(AppFormatters.dateTime(measurement.recordedAt)),
        trailing: Text(
          healthMeasurementValue(measurement, l10n),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => healthMeasurementDetail(measurement, l10n),
          ),
        ),
      ),
    );
  }
}

class _WorkoutSessionTile extends StatelessWidget {
  const _WorkoutSessionTile({required this.session});

  final WorkoutSessionModel session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.fitness_center)),
        title: Text(
          session.planTitle.isEmpty ? session.planId : session.planTitle,
        ),
        subtitle: Text(
          '${_dateTime(session.completedAt ?? session.startedAt)} • '
          '${session.durationMinutes} ${l10n.minutes}',
        ),
        trailing: Text(
          '${session.caloriesBurned.toStringAsFixed(0)} ${l10n.kcalUnit}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => workoutSessionDetail(session, l10n),
          ),
        ),
      ),
    );
  }
}

class _NutritionTile extends StatelessWidget {
  const _NutritionTile({required this.entry});

  final NutritionEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.restaurant_outlined)),
        title: Text(entry.name),
        subtitle: Text(
          '${mealTypeLabel(entry.mealType, l10n)} • '
          '${_dateTime(entry.consumedAt)}',
        ),
        trailing: Text(
          '${entry.calories.round()} ${l10n.kcalUnit}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => nutritionEntryDetail(entry, l10n),
          ),
        ),
      ),
    );
  }
}

class _BodyMetricTile extends StatelessWidget {
  const _BodyMetricTile({required this.metric});

  final BodyMetric metric;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parts = <String>[
      if (metric.weightKg != null) '${metric.weightKg!.toStringAsFixed(1)} kg',
      if (metric.bodyFatPercent != null)
        '${metric.bodyFatPercent!.toStringAsFixed(1)}% ${l10n.bodyFatPercent}',
      if (metric.muscleMassKg != null)
        '${metric.muscleMassKg!.toStringAsFixed(1)} kg ${l10n.muscleMassKg}',
      if (metric.waistCm != null)
        '${metric.waistCm!.toStringAsFixed(1)} cm ${l10n.waistCm}',
    ];
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.monitor_weight_outlined)),
        title: Text(parts.isEmpty ? l10n.addMeasurement : parts.join(' · ')),
        subtitle: Text(_dateTime(metric.measuredAt)),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => bodyMetricDetail(metric, l10n),
          ),
        ),
      ),
    );
  }
}

class _SymptomHistoryTile extends StatelessWidget {
  const _SymptomHistoryTile({required this.result});

  final SymptomCheckResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: AppExpansionTile(
        leading: const CircleAvatar(
          child: Icon(Icons.medical_information_outlined),
        ),
        title: Text(
          result.conditions.isEmpty
              ? l10n.symptomChecker
              : result.conditions.first.name,
        ),
        subtitle: Text(
          '${result.urgencyLabel} • ${_dateTime(result.createdAt)}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        children: [
          if (result.conditions.isNotEmpty) ...[
            Text(
              l10n.historyConditions,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            for (final condition in result.conditions)
              Text('• ${condition.name} (${condition.matchPercent}%)'),
            const SizedBox(height: 8),
          ],
          if (result.redFlags.isNotEmpty) ...[
            Text(
              l10n.historyRedFlags,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.error,
              ),
            ),
            for (final flag in result.redFlags)
              Text('• $flag', style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: 8),
          ],
          if (result.recommendations.isNotEmpty) ...[
            Text(
              l10n.historyRecommendations,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            for (final item in result.recommendations) Text('• $item'),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => symptomDetail(result, l10n),
                ),
              ),
              child: Text(l10n.viewDetail),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalSnapshotTile extends StatelessWidget {
  const _GoalSnapshotTile({required this.goals});

  final FitnessGoals goals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => goalSnapshotDetail(goals, l10n),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.flag_outlined, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.goalsAndTargets,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              if (goals.updatedAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${l10n.historyUpdatedAt}: ${_dateTime(goals.updatedAt)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Text('${l10n.dailyCalorieTarget}: ${goals.dailyCalorieTarget}'),
              Text('${l10n.dailyActiveMinutes}: ${goals.dailyActiveMinutes}'),
              Text('${l10n.dailyStepTarget}: ${goals.dailyStepTarget}'),
              Text('${l10n.weeklyWorkoutTarget}: ${goals.weeklyWorkoutTarget}'),
              if (goals.targetWeightKg != null)
                Text(
                  '${l10n.targetWeightLabel}: '
                  '${goals.targetWeightKg!.toStringAsFixed(1)} kg',
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String _dateTime(DateTime? value) => value == null
    ? '--'
    : '${AppFormatters.date(value)} • ${AppFormatters.time(value)}';
