import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/progress/models/progress_models.dart';

void main() {
  test('progress overview parses activities and the ML envelope', () {
    final overview = ProgressOverview.fromJson({
      'consistencyPercent': 14,
      'completedWorkouts': 1,
      'caloriesBurned': 6.33,
      'activeDays': 1,
      'activeMinutes': 2,
      'totalSessions': 2,
      'averageHeartRate': 88,
      'days': [
        {
          'date': '2026-12-20',
          'activeMinutes': 2,
          'caloriesBurned': 6.33,
          'goalPercent': 7,
        },
      ],
      'activities': [
        {
          'id': 'a1',
          'kind': 'workout',
          'title': 'Workout Full Body Beginner',
          'startedAt': '2026-12-20T02:09:24+07:00',
          'durationMinutes': 1,
          'calories': 6,
          'source': 'workout_session',
        },
      ],
      'intelligence': {
        'status': 'ok',
        'confidence': 0.55,
        'dataQuality': 'high',
        'result': <String, dynamic>{},
        'models': {
          'predictions': {
            'fitness': {'value': 60.0},
          },
        },
      },
    });

    expect(overview.activeMinutes, 2);
    expect(overview.totalSessions, 2);
    expect(overview.averageHeartRate, 88);
    expect(overview.days.single.activeMinutes, 2);
    expect(overview.activities, hasLength(1));
    expect(overview.activities.single.kind, ActivityKind.workout);
    expect(
      overview.intelligence?.models['predictions'],
      isA<Map<String, dynamic>>(),
    );
  });

  test('progress overview tolerates an empty intelligence payload', () {
    final overview = ProgressOverview.fromJson({
      'consistencyPercent': 0,
      'intelligence': <String, dynamic>{},
    });

    expect(overview.intelligence, isNull);
    expect(overview.activities, isEmpty);
  });
}
