import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/empty_state.dart';
import 'package:mobile/common/widgets/error_state.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';
import 'package:mobile/common/widgets/workout_plan_card.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/features/workout/workout_labels.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/locale/reload_on_locale.dart';

import '../controllers/gym_controller.dart';
import '../models/gym_models.dart';
import 'package:mobile/features/workout/widgets/personalized_plan_card.dart';
import 'gym_detail_screen.dart';

/// Gym catalog: barbell, dumbbell, machine, and cable plans with strength
/// totals for the whole catalog.
class GymScreen extends StatefulWidget {
  const GymScreen({super.key, this.loader});

  /// Optional loader for tests; production resolves [GymRepository] through
  /// the controller.
  final Future<GymCatalog> Function()? loader;

  @override
  State<GymScreen> createState() => _GymScreenState();
}

class _GymScreenState extends State<GymScreen>
    with ReloadOnLocaleChange<GymScreen> {
  late final GymController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GymController(loader: widget.loader);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shouldReloadForLocale(context)) _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openPlan(WorkoutPlanModel plan) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => GymDetailScreen(plan: plan)),
    );
    if (mounted) await _controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final state = _controller.state;
        final catalog = state.data;
        return RefreshIndicator(
          onRefresh: _controller.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
            children: [
              Text(
                l10n.gymTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.gymSubtitle,
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              if (state.isLoading || state.isIdle) ...[
                const FitSenseLoadingSkeleton(height: 92, radius: 24),
                const SizedBox(height: 12),
                const FitSenseLoadingSkeleton(height: 120, radius: 24),
              ] else if (state.hasError)
                FitSenseErrorState(
                  title: l10n.gymTitle,
                  message: l10n.loadFailedMessage,
                  retryLabel: l10n.retry,
                  onRetry: _controller.load,
                )
              else if (catalog != null) ...[
                _GymStats(catalog: catalog, l10n: l10n),
                if (catalog.bodyProfile != null) ...[
                  const SizedBox(height: 12),
                  _BodyProfileCard(
                    profile: catalog.bodyProfile!,
                    l10n: l10n,
                  ),
                  const SizedBox(height: 12),
                  PersonalizedPlanCard(profile: catalog.bodyProfile!),
                ],
                if (catalog.equipment.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Material(
                    type: MaterialType.transparency,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in catalog.equipment)
                          Chip(label: Text(item)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (catalog.plans.isEmpty)
                  FitSenseEmptyState(
                    icon: Icons.fitness_center_outlined,
                    title: l10n.gymTitle,
                    message: l10n.plansSessions,
                  )
                else
                  for (final plan in catalog.plans) ...[
                    WorkoutPlanCard(
                      title: plan.title,
                      subtitle: plan.description,
                      focusLabel: plan.focus,
                      durationLabel: '${plan.durationMinutes} ${l10n.minutes}',
                      exerciseLabel:
                          '${plan.exercises.length} ${l10n.exercises}',
                      caloriesLabel: plan.estimatedCalories > 0
                          ? '${plan.estimatedCalories} ${l10n.kcalUnit}'
                          : null,
                      isFeatured: plan.isFeatured,
                      onPressed: () => _openPlan(plan),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _GymStats extends StatelessWidget {
  const _GymStats({required this.catalog, required this.l10n});

  final GymCatalog catalog;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 24,
          runSpacing: 14,
          children: [
            _stat(
              scheme,
              Icons.local_fire_department_outlined,
              '${catalog.estimatedCalories} ${l10n.kcalUnit}',
              l10n.calories,
            ),
            _stat(
              scheme,
              Icons.fitness_center,
              '${catalog.totalExercises}',
              l10n.exercises,
            ),
            _stat(
              scheme,
              Icons.repeat,
              '${catalog.totalSets}',
              l10n.workoutSetsLabel,
            ),
            _stat(
              scheme,
              Icons.format_list_numbered,
              '${catalog.totalRepetitions}',
              l10n.workoutRepsLabel,
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(
    ColorScheme scheme,
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: scheme.primary),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _BodyProfileCard extends StatelessWidget {
  const _BodyProfileCard({required this.profile, required this.l10n});

  final BodyProfileModel profile;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.monitor_weight_outlined, color: scheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (profile.bmi != null)
                        Text(
                          [
                            '${l10n.bmiLabel}: ${profile.bmi!.toStringAsFixed(1)}',
                            if (profile.bmiCategory != null)
                              bmiCategoryLabel(profile.bmiCategory, l10n),
                          ].join(' · '),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      if (profile.idealMinKg != null &&
                          profile.idealMaxKg != null)
                        Text(
                          '${l10n.idealWeightLabel}: '
                          '${profile.idealMinKg!.toStringAsFixed(1)} - '
                          '${profile.idealMaxKg!.toStringAsFixed(1)} kg',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (profile.weightKg != null)
                  Text(
                    '${profile.weightKg!.toStringAsFixed(0)} kg',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
            if (profile.goal != null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.flag_outlined, size: 16),
                    label: Text(workoutGoalLabel(profile.goal, l10n)),
                  ),
                  if (profile.recommendedCalories != null)
                    Chip(
                      avatar: const Icon(
                        Icons.local_fire_department_outlined,
                        size: 16,
                      ),
                      label: Text(
                        '${profile.recommendedCalories} ${l10n.kcalUnit}',
                      ),
                    ),
                  if (profile.proteinTargetG != null)
                    Chip(
                      avatar: const Icon(Icons.egg_outlined, size: 16),
                      label: Text(
                        '${profile.proteinTargetG} g '
                        '${l10n.workoutProteinShort}',
                      ),
                    ),
                  if (profile.maxHeartRate != null)
                    Chip(
                      avatar: const Icon(Icons.favorite_outline, size: 16),
                      label: Text(
                        '${l10n.workoutMaxHeartRate}: ${profile.maxHeartRate}',
                      ),
                    ),
                  if (profile.waterTargetMl != null)
                    Chip(
                      avatar: const Icon(Icons.water_drop_outlined, size: 16),
                      label: Text(
                        '${l10n.workoutWaterTarget}: ${profile.waterTargetMl} ml',
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
