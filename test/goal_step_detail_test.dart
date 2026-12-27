import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/goals/screens/goal_step_detail_screen.dart';
import 'package:mobile/features/goals/models/goal_plan_models.dart';
import 'package:mobile/router/route_names.dart';

GoalPlanModel detailPlan({bool stepCompleted = false}) => GoalPlanModel.fromJson({
  'goal': 'gain_muscle',
  'goalLabel': 'Tambah otot',
  'profileComplete': true,
  'title': 'Rencana menambah otot',
  'summary': 'Bangun otot secara bertahap.',
  'safetyNotices': ['Hentikan jika nyeri tajam.'],
  'steps': [
    {
      'id': 'gain_muscle-technique',
      'order': 2,
      'title': 'Kuasai teknik',
      'description': 'Pelajari pola gerak sebelum menambah beban.',
      'instructions': [
        'Atur posisi awal dan kencangkan inti tubuh.',
        'Gunakan rentang gerak yang nyaman.',
        'Hentikan gerakan bila muncul nyeri tajam.',
      ],
      'estimatedMinutes': 15,
      'route': RouteNames.goalStep('gain_muscle', 'technique'),
      'completed': stepCompleted,
    },
  ],
  'nutrition': {
    'calorieTarget': 2500,
    'calorieAdjustment': 250,
    'proteinTargetG': 126,
    'waterTargetMl': 2450,
    'guidance': ['Sebarkan protein sepanjang hari.'],
  },
  'training': {
    'category': 'gym',
    'planIds': ['hypertrophy-beginner'],
    'guidance': ['Berikan jeda pemulihan.'],
  },
  'progress': {
    'currentWeightKg': 70,
    'targetWeightKg': 73,
    'completionPercent': 0,
    'weeklyChangeKg': 0,
    'completedSteps': 0,
  },
  'confidence': 0.8,
  'modelVersion': 'goal-plan-v1',
  'ruleVersion': 'goal-plan-rules-v1',
  'limitations': ['Bukan diagnosis medis.'],
});

void main() {
  test('creates a stable route for every goal tutorial point', () {
    expect(
      RouteNames.goalStep('gain_weight', 'nutrition'),
      '/goals/gain_weight/nutrition',
    );
    expect(
      RouteNames.goalStep('lose_weight', 'cardio'),
      '/goals/lose_weight/cardio',
    );
  });

  testWidgets('detail screen renders all instructions from the plan', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GoalStepDetailScreen(
          goal: 'gain_muscle',
          stepId: 'gain_muscle-technique',
          loader: () async => detailPlan(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Kuasai teknik'), findsOneWidget);
    expect(find.textContaining('Atur posisi awal'), findsOneWidget);
    expect(find.textContaining('rentang gerak'), findsOneWidget);
    expect(find.text('15 menit'), findsOneWidget);
  });

  testWidgets('detail retry reloads without returning a Future from setState', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: GoalStepDetailScreen(
          goal: 'gain_muscle',
          stepId: 'gain_muscle-technique',
          loader: () async {
            attempts++;
            if (attempts == 1) throw StateError('temporary failure');
            return detailPlan();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Coba lagi'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.textContaining('Kuasai teknik'), findsOneWidget);
  });

  testWidgets('detail toggle reloads the plan through the injected loader', (
    tester,
  ) async {
    final plans = <GoalPlanModel>[
      detailPlan(),
      detailPlan(stepCompleted: true),
    ];
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: GoalStepDetailScreen(
          goal: 'gain_muscle',
          stepId: 'gain_muscle-technique',
          loader: () async {
            calls++;
            return plans.removeAt(0);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, 1);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();

    expect(calls, 2);
    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, isTrue);
  });
}
