import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/goals/screens/gain_muscle_goal_screen.dart';
import 'package:mobile/features/goals/screens/gain_weight_goal_screen.dart';
import 'package:mobile/features/goals/screens/lose_weight_goal_screen.dart';
import 'package:mobile/features/goals/models/goal_plan_models.dart';

GoalPlanModel _plan(String goal, String label) => GoalPlanModel.fromJson({
  'goal': goal,
  'goalLabel': label,
  'profileComplete': true,
  'title': label,
  'summary': 'Summary',
  'safetyNotices': ['Stop if pain occurs.'],
  'steps': [
    {
      'id': '$goal-baseline',
      'order': 1,
      'title': 'Baseline',
      'description': 'Record your baseline.',
      'instructions': ['Record it.'],
      'estimatedMinutes': 10,
      'route': '/goals/$goal/baseline',
      'completed': false,
    },
  ],
  'nutrition': {
    'calorieTarget': 2500,
    'calorieAdjustment': 250,
    'proteinTargetG': 130,
    'waterTargetMl': 2450,
    'guidance': ['Eat consistently.'],
  },
  'training': {'category': 'gym', 'planIds': [], 'guidance': []},
  'progress': {
    'currentWeightKg': 70.0,
    'targetWeightKg': 73.0,
    'completionPercent': 0.0,
    'weeklyChangeKg': 0.0,
    'completedSteps': 0,
  },
  'confidence': 0.8,
  'modelVersion': 'goal-plan-v1',
  'ruleVersion': 'goal-plan-rules-v1',
  'limitations': ['Not a diagnosis.'],
});

void main() {
  testWidgets('goal screens render unified goal flow (Google Fit-style entry)', (tester) async {
    for (final entry in [
      ('gain_weight', const GainWeightGoalScreen()),
      ('gain_muscle', const GainMuscleGoalScreen()),
      ('lose_weight', const LoseWeightGoalScreen()),
    ]) {
      await tester.pumpWidget(MaterialApp(
        home: switch (entry.$1) {
          'gain_weight' => GainWeightGoalScreen(loader: () async => _plan('gain_weight', 'Tambah berat badan')),
          'gain_muscle' => GainMuscleGoalScreen(loader: () async => _plan('gain_muscle', 'Menambah otot')),
          _ => LoseWeightGoalScreen(loader: () async => _plan('lose_weight', 'Mengurangi berat badan')),
        },
      ));
      await tester.pumpAndSettle();
      expect(find.byType(Scaffold), findsWidgets);
    }
  });
}
