import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/models/api_failure.dart';
import 'package:mobile/features/activity/controllers/activity_controller.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/authentication/controllers/authentication_controller.dart';
import 'package:mobile/features/authentication/models/auth_models.dart';
import 'package:mobile/features/health/controllers/health_controller.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/home/controllers/home_controller.dart';
import 'package:mobile/features/home/models/home_model.dart';
import 'package:mobile/features/insights/controllers/insights_controller.dart';
import 'package:mobile/features/insights/models/insight_models.dart';
import 'package:mobile/features/personalization/controllers/personalization_controller.dart';
import 'package:mobile/features/personalization/models/profile_models.dart';
import 'package:mobile/features/progress/controllers/progress_controller.dart';
import 'package:mobile/features/progress/models/progress_models.dart';
import 'package:mobile/features/workout/controllers/workout_controller.dart';
import 'package:mobile/features/workout/models/workout_models.dart';

HomeModel _home() => HomeModel(
  date: DateTime(2026, 12, 11),
  activeMinutes: 40,
  caloriesBurned: 300,
  completedWorkouts: 1,
  activeDays: 1,
  averageHeartRate: 72,
  consistencyPercent: 25,
  insights: const [],
);

void main() {
  test('home controller exposes loaded backend state', () async {
    final controller = HomeController(loader: () async => _home());

    await controller.load();

    expect(controller.state.data?.activeMinutes, 40);
    expect(controller.state.isSuccess, isTrue);
  });

  test('feature controllers load their typed domain models', () async {
    final activity = ActivityController(
      loader: () async =>
          const ActivityOverview(totalMinutes: 90, calories: 450),
    );
    final workout = WorkoutController(
      loader: () async => const WorkoutOverview(completed: 2, planned: 4),
    );
    final progress = ProgressController(
      loader: () async => const ProgressOverview(consistencyPercent: 50),
    );
    final insights = InsightsController(
      loader: () async => const InsightFeedModel(items: []),
    );
    final profile = PersonalizationController(
      loader: () async =>
          const ProfileDraft(firstName: 'Fit', lastName: 'Sense'),
    );

    await Future.wait([
      activity.load(),
      workout.load(),
      progress.load(),
      insights.load(),
      profile.load(),
    ]);

    expect(activity.state.data?.totalMinutes, 90);
    expect(workout.state.data?.completed, 2);
    expect(progress.state.data?.consistencyPercent, 50);
    expect(insights.state.isSuccess, isTrue);
    expect(profile.state.data?.firstName, 'Fit');
  });

  test('health controller exposes summary and server alerts', () async {
    final summary = HealthSummaryModel.fromJson({
      'date': '2026-12-11',
      'restingHeartRate': 62,
      'readingsCount': 1,
      'alerts': <dynamic>[],
    });
    final controller = HealthController(
      summaryLoader: () async => summary,
      measurementPoster: ({
        required measuredAt,
        heartRate,
        restingHeartRate,
        weightKg,
        sleepMinutes,
      }) async => const [],
    );

    await controller.loadSummary();

    expect(controller.summaryState.data?.restingHeartRate, 62);
    expect(controller.summaryState.isSuccess, isTrue);
  });

  test(
    'health controller reports measurement failures without throwing',
    () async {
      final controller = HealthController(
        summaryLoader: () async =>
            HealthSummaryModel.fromJson({'date': '2026-12-11'}),
        measurementPoster:
            ({
              required measuredAt,
              heartRate,
              restingHeartRate,
              weightKg,
              sleepMinutes,
            }) async {
              throw const ApiFailure(
                code: 'validation_error',
                message: 'Invalid heart rate',
              );
            },
      );

      await controller.submitMeasurement(
        measuredAt: DateTime(2026, 12, 11),
        heartRate: 500,
      );

      expect(controller.alertsState.hasError, isTrue);
      expect(controller.alertsState.error?.code, 'validation_error');
    },
  );

  test('authentication controller transitions to signed in', () async {
    final controller = AuthenticationController(
      signIn: () async =>
          const AuthSession(uid: 'uid-1', email: 'test@example.com'),
    );

    await controller.signInWithGoogle();

    expect(controller.state.data?.uid, 'uid-1');
    expect(controller.state.isSuccess, isTrue);
  });
}
