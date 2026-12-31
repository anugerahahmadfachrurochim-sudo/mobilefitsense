import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/data/repositories/goal_plan_repository.dart';
import 'package:mobile/utils/http/api_client.dart';

void main() {
  test('loads a typed goal plan using the selected goal path', () async {
    final apiClient = ApiClient(
      baseUrl: 'https://example.test',
      localeProvider: () => 'id',
      client: MockClient((request) async {
        expect(request.url.path, '/api/goals/plans/gain_muscle');
        expect(request.headers['Accept-Language'], 'id');
        return http.Response(
          jsonEncode({
            'goal': 'gain_muscle',
            'goalLabel': 'Tambah otot',
            'profileComplete': true,
            'title': 'Rencana tambah otot',
            'summary': 'Latihan kekuatan bertahap.',
            'safetyNotices': [],
            'steps': [],
            'nutrition': {
              'calorieTarget': 2500,
              'calorieAdjustment': 250,
              'proteinTargetG': 130,
              'waterTargetMl': 2450,
              'guidance': [],
            },
            'training': {
              'category': 'gym',
              'planIds': ['strength-beginner'],
              'guidance': [],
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
            'ruleVersion': 'goal-plan-rules-v1',
            'limitations': ['Bukan diagnosis medis.'],
          }),
          200,
        );
      }),
    );

    final plan = await GoalPlanRepository(apiClient: apiClient)
        .getPlan('gain_muscle');

    expect(plan.goal, 'gain_muscle');
    expect(plan.nutrition.proteinTargetG, 130);
  });

  test('loads the automatically recommended goal plan', () async {
    final apiClient = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        expect(request.url.path, '/api/goals/plans/recommended');
        return http.Response(
          jsonEncode({
            'goal': 'gain_muscle',
            'goalLabel': 'Gain muscle',
            'profileComplete': false,
            'title': 'Muscle-gain plan',
            'summary': 'Summary',
            'safetyNotices': [],
            'steps': [],
            'nutrition': {
              'calorieTarget': null,
              'calorieAdjustment': 250,
              'proteinTargetG': null,
              'waterTargetMl': null,
              'guidance': [],
            },
            'training': {'category': 'gym', 'planIds': [], 'guidance': []},
            'progress': {
              'currentWeightKg': null,
              'targetWeightKg': null,
              'completionPercent': 0,
              'weeklyChangeKg': 0,
              'completedSteps': 0,
            },
            'confidence': 0.2,
            'modelVersion': 'goal-plan-v1',
            'ruleVersion': 'goal-plan-rules-v1',
            'limitations': ['Incomplete profile'],
          }),
          200,
        );
      }),
    );

    final plan = await GoalPlanRepository(apiClient: apiClient)
        .getRecommended();

    expect(plan.goal, 'gain_muscle');
    expect(plan.profileComplete, isFalse);
  });

  test(
    'returns a bilingual local plan when the goal service is unavailable',
    () async {
      final apiClient = ApiClient(
        baseUrl: 'https://example.test',
        localeProvider: () => 'en',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'message': 'The ML goal-plan service is unavailable.'}),
            503,
          ),
        ),
      );

      final plan = await GoalPlanRepository(apiClient: apiClient)
          .getPlan('gain_weight');

      expect(plan.goal, 'gain_weight');
      expect(plan.title, 'Weight-gain plan');
      expect(plan.steps, isNotEmpty);
      expect(
        plan.steps.every(
          (step) => step.route.startsWith('/goals/gain_weight/'),
        ),
        isTrue,
      );
      expect(plan.profileComplete, isFalse);
    },
  );

  test(
    'offline fallback reports a completed profile when local data has height and weight',
    () async {
      final apiClient = ApiClient(
        baseUrl: 'https://example.test',
        localeProvider: () => 'en',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'message': 'The ML goal-plan service is unavailable.'}),
            503,
          ),
        ),
      );

      final plan = await GoalPlanRepository(
        apiClient: apiClient,
        profileCompleteProvider: () async => true,
      ).getRecommended();

      expect(plan.modelVersion, 'local-fallback');
      expect(plan.profileComplete, isTrue);
    },
  );

  test(
    'updates step completion in the local plan when the service is unavailable',
    () async {
      final apiClient = ApiClient(
        baseUrl: 'https://example.test',
        localeProvider: () => 'en',
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({'message': 'The goal-plan service is unavailable.'}),
            503,
          ),
        ),
      );
      final repository = GoalPlanRepository(apiClient: apiClient);

      final completedPlan = await repository.updateStep(
        goal: 'gain_muscle',
        stepId: 'gain_muscle-baseline',
        completed: true,
      );

      expect(completedPlan.modelVersion, 'local-fallback');
      expect(
        completedPlan.steps
            .firstWhere((step) => step.id == 'gain_muscle-baseline')
            .completed,
        isTrue,
      );
      expect(completedPlan.progress.completedSteps, 1);

      final reopenedPlan = await repository.updateStep(
        goal: 'gain_muscle',
        stepId: 'gain_muscle-baseline',
        completed: false,
      );

      expect(
        reopenedPlan.steps
            .firstWhere((step) => step.id == 'gain_muscle-baseline')
            .completed,
        isFalse,
      );
      expect(reopenedPlan.progress.completedSteps, 0);
    },
  );
}
