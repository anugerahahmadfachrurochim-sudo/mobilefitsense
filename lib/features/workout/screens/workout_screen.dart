import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/common/widgets/app_asset_image.dart';
import 'package:mobile/common/widgets/fit_sense_section_header.dart';
import 'package:mobile/common/widgets/workout_plan_card.dart';

import 'workout_detail_screen.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      children: [
        Text(
          l10n.workouts,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.plansSessions,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        WorkoutPlanCard(
          title: l10n.fullBodyStrength,
          subtitle: l10n.nextWorkout,
          durationLabel: '32 ${l10n.minutes}',
          exerciseLabel: '6 ${l10n.exercises}',
          isFeatured: true,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const WorkoutDetailScreen(),
            ),
          ),
        ),
        const SizedBox(height: 26),
        FitSenseSectionHeader(
          title: l10n.exercises,
          actionLabel: l10n.viewPlan,
        ),
        const SizedBox(height: 8),
        _ExerciseTile(
          iconAsset: 'assets/icons/images/equipment/yoga_mat.png',
          title: l10n.bodyweightSquat,
          detail: l10n.exerciseSetsReps(3, 12),
        ),
        _ExerciseTile(
          iconAsset: 'assets/icons/images/equipment/dumbbell.png',
          title: l10n.dumbbellPress,
          detail: l10n.exerciseSetsReps(3, 10),
        ),
        _ExerciseTile(
          iconAsset: 'assets/icons/images/equipment/shoes.png',
          title: l10n.mountainClimbers,
          detail: l10n.exerciseSetsSeconds(3, 30),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 130,
          child: AppPhoto(
            'assets/images/photos/workout_gym.jpg',
            radius: 24,
            fallbackAsset: 'assets/icons/images/equipment/gym_machine.png',
          ),
        ),
      ],
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({
    required this.iconAsset,
    required this.title,
    required this.detail,
  });

  final String iconAsset;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: scheme.secondaryContainer,
          child: AppAssetImage(iconAsset, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(detail),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
