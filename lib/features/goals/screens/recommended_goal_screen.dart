import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../models/goal_plan_models.dart';
import 'goal_flow_screen.dart';

class RecommendedGoalScreen extends StatelessWidget {
  const RecommendedGoalScreen({super.key, this.loader});

  final Future<GoalPlanModel> Function()? loader;

  @override
  Widget build(BuildContext context) => GoalFlowScreen(
    goal: 'recommended',
    loader: loader ?? () => _load(context),
  );

  Future<GoalPlanModel> _load(BuildContext context) async {
    final scoped = AppBindingsScope.maybeOf(context);
    if (scoped != null) {
      return scoped.goalPlanRepository.getRecommended();
    }
    // Production fallback; guarded so widget tests without Firebase don't crash.
    try {
      return await AppBindings.production().goalPlanRepository.getRecommended();
    } catch (e) {
      return Future<GoalPlanModel>.error(e);
    }
  }
}
