import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../goals/models/goal_models.dart';
import '../../home/models/home_model.dart';
import '../services/wear_local_store.dart';
import '../wear_scaffold.dart';

/// Detailed Goals & Daily Targets view for Wear OS, showing progress against
/// backend targets (`FitnessGoals`) and today's watch metrics.
class WearGoalsScreen extends StatefulWidget {
  const WearGoalsScreen({super.key, this.localStore});

  final WearLocalStore? localStore;

  @override
  State<WearGoalsScreen> createState() => _WearGoalsScreenState();
}

class _WearGoalsScreenState extends State<WearGoalsScreen> {
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  FitnessGoals? _goals;
  HomeModel? _home;
  WearLocalSummary _local = const WearLocalSummary();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final bindings = AppBindingsScope.maybeOf(context);
    setState(() => _loading = true);
    try {
      final local = await _localStore.loadSummary();
      FitnessGoals? goals;
      HomeModel? home;
      if (bindings != null) {
        try {
          goals = (await bindings.goalsRepository.getGoalsCached()).data;
        } catch (_) {}
        try {
          home = (await bindings.homeRepository.getHomeCached()).data;
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _local = local;
        _goals = goals;
        _home = home;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final goals = _goals;
    final home = _home;
    final activeMin = (home?.activeMinutes ?? 0) + _local.activeMinutes;
    final calories = (home?.caloriesBurned ?? 0) + _local.caloriesBurned;
    final steps = _local.steps;

    return WearScaffold(
      title: l10n.wearGoals,
      showBackButton: true,
      children: [
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: FitSenseTheme.lime,
                ),
              ),
            ),
          )
        else if (goals == null) ...[
          WearCard(
            child: Text(
              l10n.wearGoalsEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(color: FitSenseTheme.muted, fontSize: 11),
            ),
          ),
        ] else ...[
          _GoalProgressCard(
            icon: Icons.directions_run,
            color: FitSenseTheme.lime,
            label: l10n.wearGoalActiveMin,
            current: activeMin,
            target: goals.dailyActiveMinutes,
            unit: 'min',
          ),
          const SizedBox(height: 6),
          _GoalProgressCard(
            icon: Icons.local_fire_department,
            color: FitSenseTheme.orange,
            label: l10n.wearGoalCalories,
            current: calories.round(),
            target: goals.dailyCalorieTarget,
            unit: l10n.caloriesUnit,
          ),
          const SizedBox(height: 6),
          _GoalProgressCard(
            icon: Icons.directions_walk,
            color: const Color(0xFF38BDF8),
            label: l10n.wearGoalSteps,
            current: steps,
            target: goals.dailyStepTarget,
            unit: '',
          ),
          const SizedBox(height: 6),
          _GoalProgressCard(
            icon: Icons.fitness_center,
            color: Colors.purpleAccent,
            label: l10n.wearGoalWorkoutsWeek,
            current: home?.completedWorkouts ?? 0,
            target: goals.weeklyWorkoutTarget,
            unit: '',
          ),
          if (goals.targetWeightKg != null) ...[
            const SizedBox(height: 6),
            WearCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.wearGoalTargetWeight,
                      style: const TextStyle(
                        color: FitSenseTheme.muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Text(
                    '${goals.targetWeightKg!.toStringAsFixed(1)} kg',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _GoalProgressCard extends StatelessWidget {
  const _GoalProgressCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.current,
    required this.target,
    required this.unit,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int current;
  final int target;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    final suffix = unit.isEmpty ? '' : ' $unit';
    return WearCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: FitSenseTheme.muted,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$current / $target$suffix',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }
}
