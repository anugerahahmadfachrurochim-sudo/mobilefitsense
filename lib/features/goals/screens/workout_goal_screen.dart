import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../common/widgets/gym_training_card.dart';
import '../../../common/widgets/workout_training_card.dart';
import '../../../localization/app_localizations.dart';
import '../../../router/app_router.dart';
import '../../../router/route_names.dart';
import '../../body_assessment/models/adaptive_goal_models.dart';
import '../../body_assessment/services/adaptive_goal_service.dart';
import '../../body_metrics/models/body_metric_models.dart';
import '../../personalization/models/profile_models.dart';
import '../models/goal_plan_models.dart';

class WorkoutGoalScreen extends StatelessWidget {
  const WorkoutGoalScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const _TrainingModeScreen(mode: _TrainingMode.workout);
  }
}

class GymGoalScreen extends StatelessWidget {
  const GymGoalScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const _TrainingModeScreen(mode: _TrainingMode.gym);
  }
}

enum _TrainingMode { workout, gym }

class _TrainingModeScreen extends StatefulWidget {
  const _TrainingModeScreen({required this.mode});
  final _TrainingMode mode;
  @override
  State<_TrainingModeScreen> createState() => _TrainingModeScreenState();
}

class _TrainingModeScreenState extends State<_TrainingModeScreen> {
  late Future<_PageData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_PageData> _load() async {
    final bindings = AppBindingsScope.maybeOf(context) ?? AppBindings.production();
    final l10n = AppLocalizations.of(context);
    GoalPlanModel? plan;
    try {
      plan = await bindings.goalPlanRepository.getRecommended();
    } catch (_) {
      plan = null;
    }
    BodyProfile? bodyProfile;
    try {
      bodyProfile = await bindings.bodyProfileRepository.get();
    } catch (_) {}
    BodyMetric? metric;
    try {
      final items = await bindings.bodyMetricsRepository.list();
      metric = AdaptiveGoalService.pickLatestMetric(items);
    } catch (_) {
      metric = null;
    }
    ProfileDraft? canonical;
    try {
      final cached = await bindings.personalizationRepository.getProfileCached();
      canonical = cached.data;
    } catch (_) {}

    final effective = AdaptiveGoalService.resolveEffective(
      bodyProfile: bodyProfile,
      latestMetric: metric,
      canonicalProfile: canonical,
    );
    final rec = await AdaptiveGoalService.recommendWithIntelligence(
      profile: effective.profile,
      latestMetric: effective.latestMetric,
      intelligenceRepository: bindings.healthIntelligenceRepository,
      l10n: l10n,
    );
    return _PageData(plan: plan, rec: rec);
  }

  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isWorkout = widget.mode == _TrainingMode.workout;
    final title = isWorkout ? 'Workout' : 'Gym';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: FutureBuilder<_PageData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(l10n.goalPlanLoadFailedTitle, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(l10n.goalPlanLoadFailedMessage, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _reload, child: Text(l10n.goalPlanRetry)),
                ]),
              ),
            );
          }
          final data = snapshot.data;
          if (data == null) return const SizedBox.shrink();
          return _Body(mode: widget.mode, data: data, onReload: _reload);
        },
      ),
    );
  }
}

class _PageData {
  const _PageData({required this.plan, required this.rec});
  final GoalPlanModel? plan;
  final AdaptiveGoalRecommendation rec;
}


String _actionLabel(AdaptiveGoalActionStep step, String lang) {
  final en = lang == 'en';
  final p = step.params;
  switch (step.key) {
    case 'routine_schedule':
      final parts = p.split('|');
      if (parts.length == 3) {
        return en
            ? 'Routine: ${parts[0]}x/day, ${parts[1]} days/week, ${parts[2]} min/session'
            : 'Rutinitas: ${parts[0]}x/hari, ${parts[1]} hari/minggu, ${parts[2]} menit/sesi';
      }
      return en ? 'Follow the recommended routine' : 'Ikuti rutinitas yang direkomendasikan';
    case 'calorie_deficit':
      return en ? 'Maintain a safe calorie deficit (balanced portions)' : 'Jaga defisit kalori aman (porsi seimbang)';
    case 'cardio_strength_mix':
      return en ? 'Mix cardio with strength training' : 'Gabungkan kardio dengan latihan kekuatan';
    case 'daily_steps':
      return en ? 'Increase daily steps / active movement' : 'Tingkatkan langkah harian / gerak aktif';
    case 'low_impact_start':
      return en ? 'Start with low-impact sessions if needed' : 'Mulai dari sesi low-impact bila perlu';
    case 'sleep_hydration':
      return en ? 'Prioritize sleep and hydration' : 'Prioritaskan tidur dan hidrasi';
    case 'monitor_weekly':
      return en ? 'Monitor progress weekly and adjust gradually' : 'Pantau progres mingguan dan sesuaikan bertahap';
    case 'calorie_surplus':
      return en ? 'Add a safe calorie surplus (nutrient-dense foods)' : 'Tambah surplus kalori aman (makanan bergizi)';
    case 'strength_training':
      return en ? 'Do regular strength training' : 'Lakukan latihan kekuatan rutin';
    case 'protein_intake':
      return en ? 'Meet daily protein needs' : 'Penuhi kebutuhan protein harian';
    case 'strength_progressive':
      return en ? 'Progressive strength training (increase gradually)' : 'Latihan kekuatan progresif (naik bertahap)';
    case 'calorie_control':
      return en ? 'Control calories with balanced nutrition' : 'Kontrol kalori dengan nutrisi seimbang';
    default:
      final label = step.key.replaceAll('_', ' ');
      return p.isEmpty ? label : '$label ($p)';
  }
}
class _Body extends StatelessWidget {
  const _Body({required this.mode, required this.data, required this.onReload});
  final _TrainingMode mode;
  final _PageData data;
  final VoidCallback onReload;

  String _goalLabel(AppLocalizations l10n, String? goal) => switch (goal) {
        'gain_weight' => l10n.goalPlanGainWeight,
        'gain_muscle' => l10n.goalPlanGainMuscle,
        'lose_weight' => l10n.goalPlanLoseWeight,
        _ => l10n.adaptiveGoalMissingData,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final rec = data.rec;
    final plan = data.plan;
    final isWorkout = mode == _TrainingMode.workout;
    final goal = rec.goal ?? plan?.goal;

    final subtitle = isWorkout ? l10n.workoutPageSubtitle : l10n.gymPageSubtitle;

    return RefreshIndicator(
      onRefresh: () async => onReload(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(isWorkout ? 'Workout' : 'Gym', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(subtitle),
          const SizedBox(height: 16),

          // AI/ML recommendation (connected to backend intelligence)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.auto_awesome, color: scheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.adaptiveGoalTitle, style: Theme.of(context).textTheme.titleMedium)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: rec.isMlDriven ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(rec.isMlDriven ? 'AI/ML' : (l10n.locale.languageCode == 'en' ? 'Rules' : 'Aturan'),
                        style: TextStyle(fontSize: 10, color: rec.isMlDriven ? scheme.onPrimaryContainer : scheme.onSurfaceVariant)),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(_goalLabel(l10n, rec.goal), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('${l10n.adaptiveGoalConfidence}: ${rec.confidencePercentage}'),
                if (rec.reasons.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final r in rec.reasons)
                    Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $r', style: const TextStyle(fontSize: 12))),
                ],
              ]),
            ),
          ),

          // Full body data used
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l10n.bodyDataUsedAi,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (rec.measurements.isEmpty)
                  Text(l10n.adaptiveGoalNoMeasurement)
                else
                  for (final e in rec.measurements.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(children: [
                        Expanded(child: Text(e.key, style: const TextStyle(fontSize: 12))),
                        Text(e.value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async { await AppRouter.open(context, RouteNames.bodyMetrics); onReload(); },
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.adaptiveGoalUpdateMeasurements),
                ),
              ]),
            ),
          ),

          // Routine (from ML)
          if (rec.routine != null) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l10n.adaptiveGoalRoutineTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('${l10n.adaptiveGoalRoutinePerDay(rec.routine!.sessionsPerDay)} • ${l10n.adaptiveGoalRoutinePerWeek(rec.routine!.sessionsPerWeek)} • ${l10n.adaptiveGoalRoutineMinutes(rec.routine!.minutesPerSession)}'),
                  const SizedBox(height: 4),
                  Text('${l10n.adaptiveGoalRoutineRest(rec.routine!.restDaysPerWeek)} • ${l10n.adaptiveGoalRoutineFocus}: ${l10n.adaptiveGoalRoutineFocusLabel(rec.routine!.focus)}'),
                ]),
              ),
            ),
          ],

          // Mode-specific recommendation
          const SizedBox(height: 12),
          Text(l10n.recommendedForYou,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (isWorkout)
            WorkoutTrainingCard(
              title: 'Workout',
              subtitle: l10n.trainingWorkoutSubtitle,
              badge: goal == 'lose_weight' ? l10n.badgeRecommended : l10n.badgeForYou,
              highlights: [
                if (goal == 'lose_weight') l10n.highlightFatBurn,
                if (goal == 'gain_weight') l10n.highlightLightCardio,
                if (goal == 'gain_muscle') l10n.highlightEndurance,
                if (rec.routine != null) '${rec.routine!.minutesPerSession} min',
                l10n.highlightNoEquipment,
              ],
              onTap: () => AppRouter.open(context, RouteNames.recommendedGoal),
            )
          else
            GymTrainingCard(
              title: 'Gym',
              subtitle: l10n.trainingGymSubtitle,
              badge: (goal == 'gain_muscle' || goal == 'gain_weight') ? l10n.badgeRecommended : l10n.badgeForYou,
              highlights: [
                if (goal == 'gain_muscle') l10n.highlightHypertrophy,
                if (goal == 'gain_weight') l10n.highlightStrength,
                if (goal == 'lose_weight') l10n.highlightStrengthBurn,
                if (rec.routine != null) '${rec.routine!.minutesPerSession} min',
                l10n.highlightEquipment,
              ],
              onTap: () => AppRouter.open(context, RouteNames.recommendedGoal),
            ),

          const SizedBox(height: 12),
          Text(l10n.otherOption,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (isWorkout)
            GymTrainingCard(
              title: 'Gym',
              subtitle: l10n.trainingGymSubtitle,
              onTap: () => AppRouter.open(context, RouteNames.gym),
            )
          else
            WorkoutTrainingCard(
              title: 'Workout',
              subtitle: l10n.trainingWorkoutSubtitle,
              onTap: () => AppRouter.open(context, RouteNames.workout),
            ),

          // Action steps from ML
          if (rec.actionSteps.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l10n.adaptiveGoalActionStepsTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  for (final step in rec.actionSteps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('• ${_actionLabel(step, l10n.locale.languageCode)}',
                          style: const TextStyle(fontSize: 13)),
                    ),
                ]),
              ),
            ),
          ],

          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => AppRouter.open(context, RouteNames.recommendedGoal),
            icon: const Icon(Icons.auto_awesome_outlined),
            label: Text(l10n.seeFullAiRecommendation),
          ),
        ],
      ),
    );
  }
}
