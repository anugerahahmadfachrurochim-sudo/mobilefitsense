import 'package:mobile/features/health/screens/health_summary_screen.dart';
import 'package:mobile/features/health_intelligence/screens/health_assessment_screen.dart';
import 'package:mobile/features/health_intelligence/screens/symptom_checker_screen.dart';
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
];
