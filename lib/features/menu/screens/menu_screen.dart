import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/glass_card.dart';
import '../../../localization/app_localizations.dart';
import '../../../localization/language_picker.dart';
import '../../../utils/theme/theme_picker.dart';
import '../../activity/screens/activity_screen.dart';
import '../../body_metrics/screens/body_metrics_screen.dart';
import '../../goals/screens/goals_screen.dart';
import '../../health_intelligence/screens/health_assessment_screen.dart';
import '../../health_intelligence/screens/symptom_checker_screen.dart';
import '../../integrations/screens/strava_screen.dart';
import '../../nutrition/screens/nutrition_screen.dart';
import '../../personalization/screens/profile_screen.dart';
import '../../progress/screens/progress_screen.dart';
import '../../workout/screens/workout_screen.dart';

/// Feature hub shown from the bottom navigation. Text-only headers, glass
/// tiles, and Flutter vector icons.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, this.user});

  final User? user;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text(
          l10n.menu,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 20),
        _Section(
          title: l10n.healthMenu,
          tiles: [
            _MenuTile(
              icon: Icons.monitor_heart_outlined,
              title: l10n.healthAssessment,
              subtitle: l10n.healthAssessmentSubtitle,
              onTap: () => _open(context, const HealthAssessmentScreen()),
            ),
            _MenuTile(
              icon: Icons.sick_outlined,
              title: l10n.symptomChecker,
              subtitle: l10n.symptomCheckerSubtitle,
              onTap: () => _open(context, const SymptomCheckerScreen()),
            ),
            _MenuTile(
              icon: Icons.accessibility_new,
              title: l10n.bodyMetrics,
              subtitle: l10n.bodyMetricsSubtitle,
              onTap: () => _open(context, const BodyMetricsScreen()),
            ),
            _MenuTile(
              icon: Icons.restaurant_outlined,
              title: l10n.nutrition,
              onTap: () => _open(context, const NutritionScreen()),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _Section(
          title: l10n.trainingMenu,
          tiles: [
            _MenuTile(
              icon: Icons.fitness_center,
              title: l10n.workouts,
              onTap: () => _open(context, const WorkoutScreen()),
            ),
            _MenuTile(
              icon: Icons.directions_run,
              title: l10n.activity,
              onTap: () => _open(context, const ActivityScreen()),
            ),
            _MenuTile(
              icon: Icons.insights_outlined,
              title: l10n.yourProgress,
              onTap: () => _open(context, const ProgressScreen()),
            ),
            _MenuTile(
              icon: Icons.flag_outlined,
              title: l10n.goalsAndTargets,
              subtitle: l10n.goalsSubtitle,
              onTap: () => _open(context, const GoalsScreen()),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _Section(
          title: l10n.accountMenu,
          tiles: [
            _MenuTile(
              icon: Icons.person_outline,
              title: l10n.profile,
              onTap: () => _open(context, ProfileScreen(user: user)),
            ),
            _MenuTile(
              icon: Icons.link,
              title: 'Strava',
              subtitle: l10n.stravaSubtitle,
              onTap: () => _open(context, const StravaScreen()),
            ),
            _MenuTile(
              icon: Icons.translate_outlined,
              title: l10n.language,
              subtitle: l10n.isIndonesian ? l10n.indonesian : l10n.english,
              onTap: () => showFitSenseLanguagePicker(context),
            ),
            _MenuTile(
              icon: Icons.brightness_6_outlined,
              title: l10n.appearance,
              onTap: () => showFitSenseThemePicker(context),
            ),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.tiles});

  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: tiles,
        ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: colors.primary, size: 22),
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
