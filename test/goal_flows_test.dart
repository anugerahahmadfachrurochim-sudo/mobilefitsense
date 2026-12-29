import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/features/goals/screens/gain_muscle_goal_screen.dart';
import 'package:mobile/features/goals/screens/gain_weight_goal_screen.dart';
import 'package:mobile/features/goals/screens/lose_weight_goal_screen.dart';
import 'package:mobile/features/goals/models/goal_plan_models.dart';
import 'package:mobile/features/goals/screens/goal_flow_screen.dart';

GoalPlanModel plan(
  String goal,
  String label, {
  bool profileComplete = true,
  int? calorieTarget = 2500,
  int? proteinTargetG = 130,
  int? waterTargetMl = 2450,
}) => GoalPlanModel.fromJson({
  'goal': goal,
  'goalLabel': label,
  'profileComplete': profileComplete,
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
    'calorieTarget': calorieTarget,
    'calorieAdjustment': 250,
    'proteinTargetG': proteinTargetG,
    'waterTargetMl': waterTargetMl,
    'guidance': ['Eat consistently.'],
  },
  'training': {
    'category': 'gym',
    'planIds': ['strength-beginner'],
    'guidance': ['Progress gradually.'],
  },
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
  test('goal labels have Indonesian and English translations', () {
    final id = AppLocalizations(const Locale('id'));
    final en = AppLocalizations(const Locale('en'));

    expect(id.goalPlanGainWeight, 'Menambah berat badan');
    expect(en.goalPlanGainWeight, 'Gain weight');
    expect(id.goalPlanGainMuscle, 'Menambah otot');
    expect(en.goalPlanGainMuscle, 'Gain muscle');
    expect(id.goalPlanLoseWeight, 'Mengurangi berat badan');
    expect(en.goalPlanLoseWeight, 'Lose weight');
    expect(id.goalStepHowTo, 'Cara melakukan');
    expect(en.goalStepHowTo, 'How to do it');
  });

  testWidgets('goal plan retry reloads without passing a Future to setState', (
    tester,
  ) async {
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: GoalFlowScreen(
          goal: 'gain_weight',
          loader: () async {
            attempts++;
            if (attempts == 1) throw StateError('temporary failure');
            return plan('gain_weight', 'Tambah berat badan');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Coba lagi'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('Tambah berat badan'), findsOneWidget);
  });

  testWidgets(
    'incomplete profile card is localized and opens profile editing',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [
            ...GlobalMaterialLocalizations.delegates,
            AppLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('id'),
          routes: {
            '/settings/edit-profile': (_) => const Text('Edit profile page'),
          },
          home: GoalFlowScreen(
            goal: 'gain_weight',
            loader: () async => plan(
              'gain_weight',
              'Menambah berat badan',
              profileComplete: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lengkapi profil'), findsOneWidget);
      expect(
        find.text(
          'Tambahkan tinggi dan berat saat ini agar target kalori dapat dihitung.',
        ),
        findsOneWidget,
      );
      expect(find.text('Lengkapi sekarang'), findsOneWidget);

      await tester.tap(find.text('Lengkapi sekarang'));
      await tester.pumpAndSettle();
      expect(find.text('Edit profile page'), findsOneWidget);
    },
  );

  testWidgets('gain weight flow renders goal metrics and tutorial', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/goals/gain_weight/baseline': (_) => const Text('Detail page'),
        },
        home: GainWeightGoalScreen(
          loader: () async => plan('gain_weight', 'Gain weight'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gain weight'), findsWidgets);
    expect(find.text('Protein'), findsOneWidget);
    expect(find.textContaining('Stop if pain occurs.'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('Baseline'), 400);
    expect(find.textContaining('Baseline'), findsOneWidget);
    await tester.ensureVisible(find.textContaining('Baseline'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Baseline'));
    await tester.pumpAndSettle();
    expect(find.text('Detail page'), findsOneWidget);
  });

  testWidgets('gain muscle flow renders its own title', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GainMuscleGoalScreen(
          loader: () async => plan('gain_muscle', 'Gain muscle'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gain muscle'), findsWidgets);
    await tester.scrollUntilVisible(find.textContaining('Kekuatan / gym'), 400);
    expect(find.text('Kekuatan / gym'), findsOneWidget);
  });

  testWidgets('lose weight flow exposes incomplete profile state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoseWeightGoalScreen(
          loader: () async => plan(
            'lose_weight',
            'Lose weight',
            profileComplete: false,
            calorieTarget: null,
            proteinTargetG: null,
            waterTargetMl: null,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lengkapi profil'), findsOneWidget);
  });
}
