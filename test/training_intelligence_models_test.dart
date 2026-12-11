import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';
import 'package:mobile/features/integrations/models/integration_models.dart';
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

  test('strava status parses connection metadata', () {
    final status = StravaStatus.fromJson({
      'provider': 'strava',
      'configured': true,
      'connected': true,
      'externalUserId': '123',
      'lastSyncedAt': '2026-12-11T08:00:00Z',
    });
    expect(status.configured, isTrue);
    expect(status.connected, isTrue);
    expect(status.externalUserId, '123');
    expect(status.lastSyncedAt, isNotNull);
  });
}
