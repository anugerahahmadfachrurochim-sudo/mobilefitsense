import 'package:material_ui/material_ui.dart';

import 'goal_flow_screen.dart';
import '../models/goal_plan_models.dart';

class LoseWeightGoalScreen extends StatelessWidget {
  const LoseWeightGoalScreen({super.key, this.loader});
  final Future<GoalPlanModel> Function()? loader;
  @override
  Widget build(BuildContext context) =>
      GoalFlowScreen(goal: 'lose_weight', loader: loader);
}
