import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';
import 'package:mobile/features/nutrition/models/nutrition_models.dart';

void main() {
  test('nutrition diary sums totals and entries', () {
    final diary = NutritionDiary.fromJson({
      'date': '2026-12-11',
      'totals': {
        'calories': 1000,
        'proteinG': 52,
        'carbsG': 120,
        'fatG': 30,
      },
      'entries': [
        {
          'id': 'meal-1',
          'mealType': 'breakfast',
          'name': 'Oatmeal',
          'calories': 350,
          'proteinG': 12,
          'consumedAt': '2026-12-11T07:00:00Z',
        },
      ],
    });

    expect(diary.totals.calories, 1000);
    expect(diary.entries.single.name, 'Oatmeal');
    expect(diary.entries.single.consumedAt, isNotNull);
  });

  test('body metric input serializes only provided values', () {
    final input = BodyMetricInput(
      weightKg: 68.5,
      measuredAt: DateTime.utc(2026, 12, 11, 8),
    );
    expect(input.hasValue, isTrue);
    final json = input.toJson();
    expect(json['weightKg'], 68.5);
    expect(json.containsKey('bodyFatPercent'), isFalse);
  });

  test('body metric validation mirrors backend ranges', () {
    expect(
      const BodyMetricInput().validationErrorKey,
      'validation_body_metric_required',
    );
    expect(
      const BodyMetricInput(weightKg: 10).validationErrorKey,
      'validation_weight_range',
    );
    expect(
      const BodyMetricInput(bodyFatPercent: 71).validationErrorKey,
      'validation_body_fat_range',
    );
    expect(
      const BodyMetricInput(muscleMassKg: 4).validationErrorKey,
      'validation_muscle_range',
    );
    expect(
      const BodyMetricInput(waistCm: 251).validationErrorKey,
      'validation_waist_range',
    );
    expect(
      const BodyMetricInput(weightKg: 68).validationErrorKey,
      isNull,
    );
  });

  test('body profile calculates BMI from height and weight', () {
    const profile = BodyProfileInput(heightCm: 170, weightKg: 65);

    expect(profile.bmi, closeTo(22.49, 0.01));
  });

  test('body profile requires personalization fields and validates ranges', () {
    expect(
      const BodyProfileInput().validationErrorKey,
      'validation_body_profile_required',
    );
    expect(
      const BodyProfileInput(heightCm: 10, weightKg: 65).validationErrorKey,
      'validation_height_range',
    );
    expect(
      const BodyProfileInput(heightCm: 170, weightKg: 65, waistCm: 251)
          .validationErrorKey,
      'validation_waist_range',
    );
  });

}
