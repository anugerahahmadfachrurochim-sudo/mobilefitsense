import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/home/models/home_model.dart';

void main() {
  test('home model parses backend home contract', () {
    final home = HomeModel.fromJson({
      'date': '2026-12-11',
      'activeMinutes': 126,
      'caloriesBurned': 640.0,
      'completedWorkouts': 3,
      'activeDays': 4,
      'averageHeartRate': 72,
      'consistencyPercent': 75,
      'insights': [
        {
          'category': 'consistency',
          'priority': 'low',
          'title': 'Keep going',
          'summary': 'Your rhythm is building.',
          'evidence': ['3 sessions'],
          'recommendedActions': ['Recover'],
          'disclaimer': 'Habit guidance only.',
          'modelVersion': 'rules-v1',
        },
      ],
    });

    expect(home.activeMinutes, 126);
    expect(home.consistencyPercent, 75);
    expect(home.insights.single.title, 'Keep going');
  });
}
