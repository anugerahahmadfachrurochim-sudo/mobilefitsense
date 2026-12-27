import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';
import 'package:mobile/features/body_assessment/services/adaptive_goal_service.dart';

void main() {
  test('recommends weight gain from an underweight body profile', () {
    final result = AdaptiveGoalService.recommend(
      const BodyProfile(heightCm: 170, weightKg: 48, bmi: 16.61),
    );

    expect(result.goal, 'gain_weight');
    expect(result.confidence, greaterThan(0));
    expect(result.sources, contains('body_profile'));
  });

  test('recommends weight loss from an elevated BMI profile', () {
    final result = AdaptiveGoalService.recommend(
      const BodyProfile(heightCm: 170, weightKg: 90, bmi: 31.14),
    );

    expect(result.goal, 'lose_weight');
    expect(result.reasons, isNotEmpty);
  });

  test('does not guess when body data is missing', () {
    final result = AdaptiveGoalService.recommend(const BodyProfile());

    expect(result.goal, isNull);
    expect(result.missingFields, contains('heightCm'));
    expect(result.missingFields, contains('weightKg'));
  });

  test('obese case (169cm/200kg) yields lose_weight, risks, steps, routine', () async {
    final result = await AdaptiveGoalService.recommendWithIntelligence(
      profile: const BodyProfile(heightCm: 169, weightKg: 200, gender: 'male'),
    );

    expect(result.goal, 'lose_weight');
    expect(result.routine, isNotNull);
    expect(result.routine!.sessionsPerWeek, greaterThanOrEqualTo(1));
    expect(result.routine!.sessionsPerDay, greaterThanOrEqualTo(1));
    expect(result.healthRisks.any((r) => r.key == 'obesity'), isTrue);
    expect(result.actionSteps, isNotEmpty);
  });

  test('recommendWithIntelligence collects all body measurements and falls back to rules', () async {
    final result = await AdaptiveGoalService.recommendWithIntelligence(
      profile: const BodyProfile(
        heightCm: 170,
        weightKg: 65,
        waistCm: 80,
        gender: 'male',
        birthDate: null,
      ),
      latestMetric: const BodyMetric(
        id: 'm1',
        weightKg: 65,
        bodyFatPercent: 22,
        muscleMassKg: 28,
        waistCm: 80,
      ),
    );

    expect(result.goal, 'gain_muscle');
    expect(result.engine, 'rules');
    // All known measurements must be present.
    expect(result.measurements.keys.any((k) => k.toLowerCase().contains('tinggi') || k.toLowerCase().contains('height')), isTrue);
    expect(result.measurements.keys.any((k) => k.toLowerCase().contains('berat') || k.toLowerCase().contains('weight')), isTrue);
    expect(result.measurements.keys.any((k) => k.toLowerCase().contains('bmi')), isTrue);
    expect(result.measurements.keys.any((k) => k.toLowerCase().contains('pinggang') || k.toLowerCase().contains('waist')), isTrue);
    expect(result.measurements.keys.any((k) => k.toLowerCase().contains('lemak') || k.toLowerCase().contains('fat')), isTrue);
    expect(result.measurements.keys.any((k) => k.toLowerCase().contains('otot') || k.toLowerCase().contains('muscle')), isTrue);
    // Automatic routine (per day / per week) must be present.
    expect(result.routine, isNotNull);
    expect(result.routine!.sessionsPerDay, greaterThanOrEqualTo(1));
    expect(result.routine!.sessionsPerWeek, greaterThanOrEqualTo(2));
  });

  test('recommendWithIntelligence uses ML analyzer goal recommendation', () async {
    final result = await AdaptiveGoalService.recommendWithIntelligence(
      profile: const BodyProfile(heightCm: 170, weightKg: 65, waistCm: 80, gender: 'male'),
      latestMetric: const BodyMetric(id: 'm1', weightKg: 65, bodyFatPercent: 18, muscleMassKg: 30, waistCm: 78),
      analyzer: (payload) async {
        // ensure all body measurements are sent to ML
        expect(payload['height_cm'], 170);
        expect(payload['body_weight_kg'], 65);
        expect(payload['waist_cm'], 78);
        expect(payload['body_fat_percent'], 18);
        expect(payload['muscle_mass_kg'], 30);
        return {
          'result': {
            'goalRecommendation': {
              'goal': 'gain_muscle',
              'confidence': 0.91,
              'reasons': ['bmi_normal', 'body_fat_normal'],
              'engine': 'ml_hybrid_v1',
              'missingFields': <String>[],
              'scores': {'gain_weight': 0.2, 'gain_muscle': 0.7, 'lose_weight': 0.1},
              'routine': {
                'sessionsPerDay': 1,
                'sessionsPerWeek': 4,
                'minutesPerSession': 45,
                'restDaysPerWeek': 3,
                'focus': 'strength_progressive',
              },
            }
          },
          'models': {
            'modelVersion': 'test-v1',
            'goalRecommendation': {
              'goal': 'gain_muscle',
              'confidence': 0.91,
              'reasons': ['bmi_normal', 'body_fat_normal'],
              'engine': 'ml_hybrid_v1',
              'missingFields': <String>[],
              'scores': {'gain_weight': 0.2, 'gain_muscle': 0.7, 'lose_weight': 0.1},
              'routine': {
                'sessionsPerDay': 1,
                'sessionsPerWeek': 4,
                'minutesPerSession': 45,
                'restDaysPerWeek': 3,
                'focus': 'strength_progressive',
              },
            }
          }
        };
      },
    );

    expect(result.goal, 'gain_muscle');
    expect(result.isMlDriven, isTrue);
    expect(result.confidence, closeTo(0.91, 0.001));
    expect(result.sources, contains('ml_service'));
    expect(result.scores['gain_muscle'], 0.7);
    expect(result.routine, isNotNull);
    expect(result.routine!.sessionsPerDay, 1);
    expect(result.routine!.sessionsPerWeek, 4);
    expect(result.routine!.minutesPerSession, 45);
  });
}
