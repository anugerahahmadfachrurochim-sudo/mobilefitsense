import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/activity/models/activity_models.dart';

LiveActivitySession session({
  ActivityKind kind = ActivityKind.running,
  Duration elapsed = Duration.zero,
  double distanceMeters = 0,
  double elevationGainMeters = 0,
  double elevationLossMeters = 0,
  double maxSpeedKmh = 0,
  List<Duration> splits = const [],
}) {
  return LiveActivitySession(
    kind: kind,
    startedAt: DateTime(2026, 12, 11),
    elapsed: elapsed,
    distanceMeters: distanceMeters,
    elevationGainMeters: elevationGainMeters,
    elevationLossMeters: elevationLossMeters,
    maxSpeedKmh: maxSpeedKmh,
    splits: splits,
  );
}

void main() {
  test('distance is generated in meters below one kilometer', () {
    final result = session(distanceMeters: 742.4);
    expect(result.distanceMetersLabel, '742 m');
    expect(result.distanceKilometersLabel, '0.74 km');
    expect(result.distanceLabel, '742 m');
  });

  test('distance switches to kilometers above one kilometer', () {
    final result = session(distanceMeters: 5230);
    expect(result.distanceLabel, '5.23 km');
    expect(result.distanceMetersLabel, '5230 m');
  });

  test('pace and speed derive from moving time and distance', () {
    final result = session(
      elapsed: const Duration(minutes: 30),
      distanceMeters: 5000,
    );
    expect(result.paceLabel, '6:00 /km');
    expect(result.speedLabel, '10.0 km/h');
    expect(result.averageSpeedKmh, result.speedKmh);
  });

  test('pace abstains without distance', () {
    expect(session().paceLabel, '--:-- /km');
    expect(session(elapsed: const Duration(minutes: 5)).speedKmh, 0);
  });

  test('elevation, max speed, and splits are preserved', () {
    final result = session(
      elevationGainMeters: 132.6,
      elevationLossMeters: 48.2,
      maxSpeedKmh: 14.8,
      splits: const [Duration(minutes: 5, seconds: 30), Duration(minutes: 6)],
    );
    expect(result.elevationGainLabel, '133 m');
    expect(result.elevationLossLabel, '48 m');
    expect(result.maxSpeedLabel, '14.8 km/h');
    expect(result.averageSplit, const Duration(minutes: 5, seconds: 45));
  });

  test('jogging is a first-class activity kind', () {
    final record = ActivityRecord.fromJson({
      'id': 'a1',
      'kind': 'jogging',
      'title': 'Jogging',
      'startedAt': '2026-12-11T08:00:00Z',
      'durationMinutes': 30,
      'calories': 220,
    });
    expect(record.kind, ActivityKind.jogging);
    expect(record.toJson()['kind'], 'jogging');
  });

  test('calories per minute differ by sport', () {
    expect(session(kind: ActivityKind.running).caloriesPerMinute, 12);
    expect(session(kind: ActivityKind.jogging).caloriesPerMinute, 10);
    expect(session(kind: ActivityKind.cycling).caloriesPerMinute, 9);
    expect(session(kind: ActivityKind.walking).caloriesPerMinute, 5);
  });

  test('paused session keeps accumulating metrics through copyWith', () {
    final paused = session(distanceMeters: 100)
        .copyWith(isPaused: true, distanceMeters: 250);
    expect(paused.isPaused, isTrue);
    expect(paused.distanceMeters, 250);
    expect(paused.kind, ActivityKind.running);
  });
}
