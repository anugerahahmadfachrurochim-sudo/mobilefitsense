import 'package:mobile/features/goals/screens/goal_step_detail_screen.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

const _goalStepKeys = <String, List<String>>{
  'gain_weight': ['baseline', 'nutrition', 'strength', 'recovery', 'review'],
  'gain_muscle': [
    'baseline',
    'technique',
    'progression',
    'protein',
    'recovery',
  ],
  'lose_weight': ['baseline', 'nutrition', 'cardio', 'strength', 'review'],
};

final List<RouteDefinition> goalStepRoutes = [
  for (final entry in _goalStepKeys.entries)
    for (final stepKey in entry.value)
      RouteDefinition(
        name: RouteNames.goalStep(entry.key, stepKey),
        requiresAuth: true,
        builder: (context, arguments) =>
            GoalStepRouteScreen(arguments: arguments),
      ),
];
