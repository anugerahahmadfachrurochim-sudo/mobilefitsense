import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/fitness/models/fitness_models.dart';
import 'package:mobile/features/fitness/screens/fitness_screen.dart';
import 'package:mobile/features/gym/models/gym_models.dart';
import 'package:mobile/features/gym/screens/gym_screen.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/localization/app_localizations.dart';

const _exercise = ExerciseModel(
  id: 'e1',
  name: 'Bench Press',
  instructions: 'Turunkan beban ke dada.',
  sets: 4,
  repetitions: 8,
  primaryMuscles: 'Dada',
  equipment: 'Barbel',
  difficulty: 'intermediate',
  steps: ['Berbaring di bench.', 'Turunkan beban.', 'Dorong kembali.'],
  estimatedMinutes: 5,
  estimatedCalories: 40,
);

const _gymPlan = WorkoutPlanModel(
  id: 'plan-gym-push',
  title: 'Gym - Hari Dorong',
  description: 'Dada dan trisep.',
  durationMinutes: 50,
  category: 'gym',
  focus: 'Dada, trisep',
  estimatedCalories: 300,
  exercises: [_exercise],
);

const _fitnessPlan = WorkoutPlanModel(
  id: 'plan-fitness-hiit',
  title: 'Fitness - HIIT',
  description: 'Interval intensitas tinggi.',
  durationMinutes: 20,
  category: 'fitness',
  focus: 'Kardio',
  estimatedCalories: 180,
  exercises: [_exercise],
);

void main() {
  Widget app(Widget child) {
    return MaterialApp(
      localizationsDelegates: [
        ...GlobalMaterialLocalizations.delegates,
        AppLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('id'),
      home: child,
    );
  }

  testWidgets('gym screen shows strength totals and opens the plan', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        GymScreen(
          loader: () async => const GymCatalog(
            plans: [_gymPlan],
            completed: 1,
            planned: 2,
            totalExercises: 54,
            totalSets: 177,
            totalRepetitions: 589,
            equipment: ['Barbel', 'Dumbbell'],
            estimatedCalories: 1265,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gym'), findsOneWidget);
    expect(find.textContaining('1265'), findsOneWidget);
    expect(find.text('177'), findsOneWidget);
    expect(find.text('Barbel'), findsOneWidget);
    expect(find.text('Gym - Hari Dorong'), findsOneWidget);

    await tester.tap(find.text('Gym - Hari Dorong'));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);
    expect(find.text('4 set • 8 repetisi'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('Detail gerakan'), findsOneWidget);
    expect(find.textContaining('Berbaring di bench.'), findsOneWidget);
  });

  testWidgets('fitness screen shows conditioning totals and opens the plan', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        FitnessScreen(
          loader: () async => const FitnessCatalog(
            plans: [_fitnessPlan],
            completed: 0,
            planned: 1,
            totalExercises: 42,
            intervalExercises: 26,
            totalWorkSeconds: 3780,
            estimatedCalories: 788,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fitness'), findsOneWidget);
    expect(find.textContaining('788'), findsOneWidget);
    expect(find.text('1h 3m'), findsOneWidget);
    expect(find.text('Fitness - HIIT'), findsOneWidget);

    await tester.tap(find.text('Fitness - HIIT'));
    await tester.pumpAndSettle();

    expect(find.text('Bench Press'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('Detail gerakan'), findsOneWidget);
  });
}
