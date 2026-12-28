import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/goals/models/goal_plan_models.dart';

void main() {
  test('parses a complete goal plan with ordered tutorial data', () {
    final model = GoalPlanModel.fromJson({
      'goal': 'gain_muscle',
      'goalLabel': 'Tambah otot',
      'profileComplete': true,
      'title': 'Rencana tambah otot',
      'summary': 'Latihan kekuatan bertahap.',
      'safetyNotices': ['Berhenti bila nyeri tajam.'],
      'steps': [
        {
          'id': 'baseline',
          'order': 1,
          'title': 'Tetapkan baseline',
          'description': 'Catat kemampuan awal.',
          'instructions': ['Catat beban awal.'],
          'estimatedMinutes': 10,
          'route': '/goals/gain-muscle/tutorial',
          'completed': false,
        },
      ],
      'nutrition': {
        'calorieTarget': 2500,
        'calorieAdjustment': 250,
        'proteinTargetG': 130,
        'waterTargetMl': 2450,
        'guidance': ['Makan protein setiap kali makan.'],
      },
      'training': {
        'category': 'gym',
        'planIds': ['strength-beginner'],
        'guidance': ['Naikkan beban secara bertahap.'],
      },
      'progress': {
        'currentWeightKg': 70.0,
        'targetWeightKg': 73.0,
        'completionPercent': 0.0,
        'weeklyChangeKg': 0.0,
        'completedSteps': 0,
      },
      'confidence': 0.78,
      'modelVersion': 'goal-plan-v1',
      'ruleVersion': 'fitness-rules-v1',
      'limitations': ['Bukan diagnosis medis.'],
    });

    expect(model.goal, 'gain_muscle');
    expect(model.steps.single.order, 1);
    expect(model.nutrition.proteinTargetG, 130);
    expect(model.training.planIds, ['strength-beginner']);
    expect(model.progress.completedSteps, 0);
  });

  test('accepts a dynamic ML-recommended goal slug', () {
    final model = GoalPlanModel.fromJson({
      'goal': 'swim_endurance',
      'goalLabel': 'Daya tahan renang',
      'profileComplete': true,
      'title': 'Program renang',
      'summary': 'Latihan renang bertahap.',
      'steps': [],
    });
    expect(model.goal, 'swim_endurance');
    expect(model.profileComplete, isTrue);
  });

  test('rejects a malformed goal slug', () {
    expect(
      () => GoalPlanModel.fromJson({'goal': 'Not A Goal!'}),
      throwsFormatException,
    );
  });
}
