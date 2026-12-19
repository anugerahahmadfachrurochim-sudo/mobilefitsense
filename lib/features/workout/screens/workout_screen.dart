import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/common/widgets/app_asset_image.dart';
import 'package:mobile/common/widgets/fit_sense_section_header.dart';
import 'package:mobile/common/widgets/pressable_glass.dart';
import 'package:mobile/common/widgets/workout_plan_card.dart';

import 'workout_detail_screen.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    void openPlan() => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const WorkoutDetailScreen()),
    );
    return ListView(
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
        WorkoutPlanCard(
          title: l10n.fullBodyStrength,
          subtitle: l10n.nextWorkout,
          durationLabel: '32 ${l10n.minutes}',
          exerciseLabel: '6 ${l10n.exercises}',
          isFeatured: true,
          onPressed: openPlan,
        ),
        const SizedBox(height: 26),
        FitSenseSectionHeader(
          title: l10n.exercises,
          actionLabel: l10n.viewPlan,
          onAction: openPlan,
        ),
        const SizedBox(height: 8),
        _ExerciseTile(
          icon: Icons.accessibility_new,
          title: l10n.bodyweightSquat,
          detail: l10n.exerciseSetsReps(3, 12),
          onTap: openPlan,
        ),
        _ExerciseTile(
          icon: Icons.fitness_center,
          title: l10n.dumbbellPress,
          detail: l10n.exerciseSetsReps(3, 10),
          onTap: openPlan,
        ),
        _ExerciseTile(
          icon: Icons.directions_run,
          title: l10n.mountainClimbers,
          detail: l10n.exerciseSetsSeconds(3, 30),
          onTap: openPlan,
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 130,
          child: AppPhoto('assets/images/photos/workout_gym.jpg', radius: 24),
        ),
      ],
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: PressableGlass(
        padding: EdgeInsets.zero,
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          leading: CircleAvatar(
            backgroundColor: scheme.secondaryContainer,
            child: Icon(icon, color: scheme.primary),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(detail),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
