import 'package:material_ui/material_ui.dart';

import '../../../../common/widgets/app_card.dart';
import '../../../../data/models/settings_content.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../utils/constants/app_sizes.dart';
import '../../../body_metrics/screens/body_metrics_screen.dart';
import '../../../goals/screens/goals_screen.dart';
import '../../../health/screens/data_quality_screen.dart';
import '../../../health/screens/health_summary_screen.dart';
import '../../../health/screens/log_health_measurement_screen.dart';
import '../../../health/screens/recording_hub_screen.dart';
import '../../../health_intelligence/screens/health_assessment_screen.dart';
import '../../../health_intelligence/screens/symptom_checker_screen.dart';
import '../../../history/screens/history_screen.dart';
import '../../../nutrition/screens/nutrition_screen.dart';
import '../edit_profile/edit_profile_screen.dart';
import 'settings_content_widgets.dart';

class HealthDataSettingsScreen extends StatelessWidget {
  const HealthDataSettingsScreen({super.key, this.contentLoader});

  final SettingsContentRepositoryBuilder? contentLoader;

  @override
  Widget build(BuildContext context) {
    return SettingsContentPageView(
      page: 'health',
      repository: contentLoader,
      builder: (context, content) {
        final fallback = SettingsContentFallback.forPage(
          'health',
          english: !AppLocalizations.of(context).isIndonesian,
        );
        final hero = content.hero ?? fallback.hero!;
        final center =
            content.item('health.center') ?? fallback.item('health.center')!;
        final bodyMetrics =
            content.item('health.body_metrics') ??
            fallback.item('health.body_metrics')!;
        final measurements =
            content.item('health.measurements') ??
            fallback.item('health.measurements')!;
        final goals =
            content.item('health.goals') ?? fallback.item('health.goals')!;
        final assessment =
            content.item('health.assessment') ??
            fallback.item('health.assessment')!;
        final symptoms =
            content.item('health.symptoms') ??
            fallback.item('health.symptoms')!;
        final nutrition =
            content.item('health.nutrition') ??
            fallback.item('health.nutrition')!;
        final quality =
            content.item('health.quality') ?? fallback.item('health.quality')!;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              titleCase(AppLocalizations.of(context).settingsHealthData),
            ),
          ),
          body: SingleChildScrollView(
            padding: AppSizes.pagePadding,
            child: Column(
              children: [
                SettingsContentHero(
                  item: hero,
                  onPointTap: (index) => _open(context, switch (index) {
                    0 => const LogHealthMeasurementScreen(),
                    1 => const DataQualityScreen(),
                    _ => const HealthAssessmentScreen(),
                  }),
                ),
                const SizedBox(height: AppSizes.medium),
                SettingsContentCard(
                  item: center,
                  icon: Icons.health_and_safety_outlined,
                  onPointTap: (index) => _open(
                    context,
                    index == 0
                        ? const RecordingHubScreen()
                        : const HistoryScreen(),
                  ),
                ),
                const SizedBox(height: AppSizes.small),
                _HealthActionCard(
                  item: bodyMetrics,
                  icon: Icons.accessibility_new,
                  onTap: () => _open(context, const BodyMetricsScreen()),
                ),
                const SizedBox(height: AppSizes.small),
                _HealthActionCard(
                  item: measurements,
                  icon: Icons.monitor_heart_outlined,
                  onTap: () => _open(context, const HealthSummaryScreen()),
                ),
                const SizedBox(height: AppSizes.small),
                _HealthActionCard(
                  item: goals,
                  icon: Icons.flag_outlined,
                  onTap: () => _open(context, const GoalsScreen()),
                ),
                const SizedBox(height: AppSizes.small),
                _HealthActionCard(
                  item: assessment,
                  icon: Icons.assessment_outlined,
                  onTap: () => _open(context, const HealthAssessmentScreen()),
                ),
                const SizedBox(height: AppSizes.small),
                _HealthActionCard(
                  item: symptoms,
                  icon: Icons.medical_information_outlined,
                  onTap: () => _open(context, const SymptomCheckerScreen()),
                ),
                const SizedBox(height: AppSizes.small),
                _HealthActionCard(
                  item: nutrition,
                  icon: Icons.restaurant_outlined,
                  onTap: () => _open(context, const NutritionScreen()),
                ),
                const SizedBox(height: AppSizes.medium),
                SettingsContentCard(
                  item: quality,
                  icon: Icons.fact_check_outlined,
                  onPointTap: (index) => _open(context, switch (index) {
                    0 => const EditProfileScreen(),
                    1 => const HealthSummaryScreen(),
                    _ => const DataQualityScreen(),
                  }),
                ),
                const SizedBox(height: AppSizes.large),
              ],
            ),
          ),
        );
      },
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

class _HealthActionCard extends StatelessWidget {
  const _HealthActionCard({
    required this.item,
    required this.icon,
    required this.onTap,
  });

  final SettingsContentItem item;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon),
        title: Text(item.title),
        subtitle: item.subtitle == null ? null : Text(item.subtitle!),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
