import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/common/widgets/workout_plan_card.dart';
import 'package:mobile/data/repositories/workout_repository.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/features/workout/workout_labels.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import 'workout_detail_screen.dart';

/// Workouts tab backed by the real workout overview from the backend.
class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key, this.loader});

  /// Optional loader for tests; production resolves the repository from
  /// [AppBindingsScope].
  final Future<WorkoutOverview> Function()? loader;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen>
    with ReloadOnLocaleChange<WorkoutScreen> {
  WorkoutOverview? _overview;
  bool _loading = true;
  bool _error = false;
  String _category = 'all';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!shouldReloadForLocale(context)) return;
    _load();
  }

  Future<void> _load() async {
    final loader = widget.loader;
    final WorkoutRepository? repository = loader == null
        ? AppBindingsScope.maybeOf(context)?.workoutRepository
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

  Future<void> _openPlan(WorkoutPlanModel plan) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => WorkoutDetailScreen(plan: plan)),
    );
    if (mounted) await _load();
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
            l10n.workoutsTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.plansSessions,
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
        FitSenseLoadingSkeleton(height: 120, radius: 24),
        SizedBox(height: 12),
        FitSenseLoadingSkeleton(height: 120, radius: 24),
      ];
    }
    if (_error) {
      return [
        FitSenseErrorState(
          title: l10n.workoutsTitle,
          message: l10n.loadFailedMessage,
          retryLabel: l10n.retry,
          onRetry: _load,
        ),
      ];
    }
    final overview = _overview ?? const WorkoutOverview();
    if (overview.plans.isEmpty) {
      return [
        FitSenseEmptyState(
          icon: Icons.fitness_center_outlined,
          title: l10n.workoutsTitle,
          message: l10n.plansSessions,
        ),
      ];
    }
    final categories = [
      'all',
      ...{for (final plan in overview.plans) plan.category},
    ];
    final plans = _category == 'all'
        ? overview.plans
        : overview.plans
              .where((plan) => plan.category == _category)
              .toList(growable: false);
    return [
      Material(
        type: MaterialType.transparency,
        child: SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final category in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      category == 'all'
                          ? l10n.workoutFilterAll
                          : workoutCategoryLabel(category, l10n),
                    ),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      for (final plan in plans) ...[
        WorkoutPlanCard(
          title: plan.title,
          subtitle: plan.description,
          categoryLabel: workoutCategoryLabel(plan.category, l10n),
          focusLabel: plan.focus,
          durationLabel: '${plan.durationMinutes} ${l10n.minutes}',
          exerciseLabel: '${plan.exercises.length} ${l10n.exercises}',
          isFeatured: plan.isFeatured,
          onPressed: () => _openPlan(plan),
        ),
        const SizedBox(height: 12),
      ],
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: MetricStatCard(
              icon: Icons.check_circle_outline,
              value: '${overview.completed}',
              label: l10n.completed,
              tint: const Color(0xFFE9FBC4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MetricStatCard(
              icon: Icons.event_available_outlined,
              value: '${overview.planned}',
              label: l10n.planned,
              tint: const Color(0xFFE2F4FF),
            ),
          ),
        ],
      ),
    ];
  }
}
