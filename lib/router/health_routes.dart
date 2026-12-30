import 'package:mobile/features/body_metrics/screens/body_metrics_screen.dart';
import 'package:mobile/features/health/screens/health_summary_screen.dart';
import 'package:mobile/features/health_intelligence/screens/health_assessment_screen.dart';
import 'package:mobile/features/health_intelligence/screens/symptom_checker_screen.dart';
import 'package:mobile/features/nutrition/screens/nutrition_screen.dart';
import 'package:mobile/features/mindfulness/screens/calm_screen.dart';
import 'package:mobile/features/sleep/screens/sleep_screen.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

final List<RouteDefinition> healthRoutes = [
  RouteDefinition(
    name: RouteNames.healthSummary,
    builder: (context, arguments) => const HealthSummaryScreen(),
  ),
  RouteDefinition(
    name: RouteNames.healthAssessment,
    builder: (context, arguments) => const HealthAssessmentScreen(),
  ),
  RouteDefinition(
    name: RouteNames.symptomChecker,
    builder: (context, arguments) => const SymptomCheckerScreen(),
  ),
  RouteDefinition(
    name: RouteNames.bodyMetrics,
    requiresAuth: true,
    builder: (context, arguments) => const BodyMetricsScreen(),
  ),
  RouteDefinition(
    name: RouteNames.nutrition,
    requiresAuth: true,
    builder: (context, arguments) => const NutritionScreen(),
  ),
  RouteDefinition(
    name: RouteNames.sleep,
    requiresAuth: true,
    builder: (context, arguments) => const SleepScreen(),
  ),
  RouteDefinition(
    name: RouteNames.calm,
    requiresAuth: true,
    builder: (context, arguments) => const CalmScreen(),
  ),
];
