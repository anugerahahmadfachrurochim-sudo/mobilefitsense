import 'package:mobile/common/widgets/standalone_tab_scaffold.dart';
import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/body_metrics/screens/body_metrics_screen.dart';
import 'package:mobile/features/goals/screens/goals_screen.dart';
import 'package:mobile/features/insights/screens/insights_screen.dart';
import 'package:mobile/features/nutrition/screens/nutrition_screen.dart';
import 'package:mobile/features/progress/screens/progress_screen.dart';
import 'package:mobile/features/workout/screens/workout_screen.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

final List<RouteDefinition> fitnessRoutes = [
  RouteDefinition(
    name: RouteNames.activity,
    builder: (context, arguments) => StandaloneTabScaffold(
      title: AppLocalizations.of(context).activity,
      child: const ActivityScreen(),
    ),
  ),
  RouteDefinition(
    name: RouteNames.workout,
    builder: (context, arguments) => StandaloneTabScaffold(
      title: AppLocalizations.of(context).workouts,
      child: const WorkoutScreen(),
    ),
  ),
  RouteDefinition(
    name: RouteNames.progress,
    builder: (context, arguments) => StandaloneTabScaffold(
      title: AppLocalizations.of(context).yourProgress,
      child: const ProgressScreen(),
    ),
  ),
  RouteDefinition(
    name: RouteNames.nutrition,
    builder: (context, arguments) => const NutritionScreen(),
  ),
  RouteDefinition(
    name: RouteNames.bodyMetrics,
    builder: (context, arguments) => const BodyMetricsScreen(),
  ),
  RouteDefinition(
    name: RouteNames.goals,
    builder: (context, arguments) => const GoalsScreen(),
  ),
  RouteDefinition(
    name: RouteNames.insights,
    builder: (context, arguments) => const InsightsScreen(),
  ),
];
