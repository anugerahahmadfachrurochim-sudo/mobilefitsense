import 'package:mobile/features/goals/screens/recommended_goal_screen.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

/// Unified Google-Fit-style entry: olahraga/latihan fisik diarahkan ke
/// rekomendasi tujuan otomatis (ML/DL) berbasis seluruh data tubuh.
final List<RouteDefinition> fitnessRoutes = [
  RouteDefinition(
    name: RouteNames.workout,
    requiresAuth: true,
    builder: (context, arguments) => const RecommendedGoalScreen(),
  ),
  RouteDefinition(
    name: RouteNames.gym,
    requiresAuth: true,
    builder: (context, arguments) => const RecommendedGoalScreen(),
  ),
  RouteDefinition(
    name: RouteNames.fitness,
    requiresAuth: true,
    builder: (context, arguments) => const RecommendedGoalScreen(),
  ),
];
