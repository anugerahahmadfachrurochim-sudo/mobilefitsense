import 'package:mobile/features/goals/screens/gym_goal_screen.dart';
import 'package:mobile/features/goals/screens/workout_goal_screen.dart'
    show WorkoutGoalScreen;
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

final List<RouteDefinition> fitnessRoutes = [
  RouteDefinition(
    name: RouteNames.workout,
    requiresAuth: true,
    builder: (context, arguments) => const WorkoutGoalScreen(),
  ),
  RouteDefinition(
    name: RouteNames.gym,
    requiresAuth: true,
    builder: (context, arguments) => const GymGoalScreen(),
  ),
];
