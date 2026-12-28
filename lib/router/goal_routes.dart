import 'package:mobile/features/body_assessment/screens/body_assessment_screen.dart';
import 'package:mobile/features/goals/screens/gain_muscle_goal_screen.dart';
import 'package:mobile/features/goals/screens/gain_weight_goal_screen.dart';
import 'package:mobile/features/goals/screens/goals_screen.dart';
import 'package:mobile/features/goals/screens/lose_weight_goal_screen.dart';
import 'package:mobile/features/goals/screens/recommended_goal_screen.dart';
import 'package:mobile/features/goals/screens/workout_goal_screen.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

final List<RouteDefinition> goalRoutes = [
  RouteDefinition(
    name: RouteNames.goals,
    requiresAuth: true,
    builder: (context, arguments) => const GoalsScreen(),
  ),
  RouteDefinition(
    name: RouteNames.bodyAssessment,
    requiresAuth: true,
    builder: (context, arguments) => const BodyAssessmentScreen(),
  ),
  RouteDefinition(
    name: RouteNames.recommendedGoal,
    requiresAuth: true,
    builder: (context, arguments) => const RecommendedGoalScreen(),
  ),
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
  RouteDefinition(
    name: RouteNames.gainWeight,
    requiresAuth: true,
    builder: (context, arguments) => const GainWeightGoalScreen(),
  ),
  RouteDefinition(
    name: RouteNames.gainMuscle,
    requiresAuth: true,
    builder: (context, arguments) => const GainMuscleGoalScreen(),
  ),
  RouteDefinition(
    name: RouteNames.loseWeight,
    requiresAuth: true,
    builder: (context, arguments) => const LoseWeightGoalScreen(),
  ),
];
