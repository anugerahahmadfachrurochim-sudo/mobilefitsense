import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

/// Snapshot of what the platform health store holds for today.
///
/// On Android the store is Health Connect, on iOS it is Apple Health. Both
/// receive data from smartwatches (Galaxy Watch, Apple Watch, Garmin, ...)
/// through their companion apps, so reading here also reads the watch.
class PlatformHealthSnapshot {
  const PlatformHealthSnapshot({
    this.steps = 0,
    this.calories = 0,
    this.distanceMeters = 0,
    this.heartRate,
    this.sleepMinutes = 0,
    this.oxygenSaturation,
    this.weightKg,
  });

  final int steps;
  final double calories;
  final double distanceMeters;
  final int? heartRate;
  final int sleepMinutes;
  final double? oxygenSaturation;
  final double? weightKg;

  bool get isEmpty =>
      steps == 0 &&
      calories == 0 &&
      distanceMeters == 0 &&
      heartRate == null &&
      sleepMinutes == 0;
}

/// Bridges FitSense with the platform health store (Health Connect on
/// Android, HealthKit on iOS), the hub smartwatches sync their data into.
class PlatformHealthService {
  PlatformHealthService({Health? health}) : _health = health ?? Health();

  final Health _health;
  bool _configured = false;

  static const readTypes = [
    HealthDataType.STEPS,
    HealthDataType.HEART_RATE,
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.TOTAL_CALORIES_BURNED,
    HealthDataType.DISTANCE_WALKING_RUNNING,
    HealthDataType.BLOOD_OXYGEN,
    HealthDataType.WEIGHT,
  ];

  static const writeTypes = [
    HealthDataType.WORKOUT,
    HealthDataType.TOTAL_CALORIES_BURNED,
    HealthDataType.DISTANCE_DELTA,
  ];

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  /// Whether the platform health store can be used on this device.
  Future<bool> isAvailable() async {
    await _ensureConfigured();
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    final status = await _health.getHealthConnectSdkStatus();
    return status == HealthConnectSdkStatus.sdkAvailable;
  }

  /// Whether FitSense has been granted read access to at least one wearable
  /// metric. On iOS HealthKit never discloses read authorization, so access is
  /// assumed and reads are still attempted (they simply return no samples).
  Future<bool> hasReadAccess() async {
    await _ensureConfigured();
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      for (final type in readTypes) {
        final granted = await _health.hasPermissions([
          type,
        ], permissions: [HealthDataAccess.READ]);
        if (granted ?? false) return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Opens the permission dialog for reading wearable data and writing
  /// FitSense activities back to the store.
  Future<bool> requestAccess() async {
    await _ensureConfigured();
    final types = [...readTypes, ...writeTypes];
    final permissions = [
      for (final _ in readTypes) HealthDataAccess.READ,
      for (final _ in writeTypes) HealthDataAccess.READ_WRITE,
    ];
    return _health.requestAuthorization(types, permissions: permissions);
  }

  /// Reads today's wearable data. Sleep is summed from the last evening so a
  /// night that started before midnight is still counted.
  Future<PlatformHealthSnapshot> readToday({DateTime? now}) async {
    await _ensureConfigured();
    final end = now ?? DateTime.now();
    final midnight = DateTime(end.year, end.month, end.day);
    final steps = await _health.getTotalStepsInInterval(midnight, end);
    final points = await _health.getHealthDataFromTypes(
      types: readTypes.where((type) => type != HealthDataType.STEPS).toList(),
      startTime: midnight.subtract(const Duration(hours: 8)),
      endTime: end,
    );

    var calories = 0.0;
    var distance = 0.0;
    var sleepMinutes = 0;
    int? heartRate;
    DateTime? heartRateAt;
    double? oxygen;
    double? weight;
    for (final point in points) {
      final value = point.value;
      if (value is! NumericHealthValue) continue;
      final number = value.numericValue.toDouble();
      switch (point.type) {
        case HealthDataType.TOTAL_CALORIES_BURNED:
          calories += number;
        case HealthDataType.DISTANCE_WALKING_RUNNING:
          distance += number;
        case HealthDataType.SLEEP_ASLEEP:
          sleepMinutes += point.dateTo.difference(point.dateFrom).inMinutes;
        case HealthDataType.HEART_RATE:
          if (heartRateAt == null || point.dateTo.isAfter(heartRateAt)) {
            heartRateAt = point.dateTo;
            heartRate = number.round();
          }
        case HealthDataType.BLOOD_OXYGEN:
          oxygen = number <= 1 ? number * 100 : number;
        case HealthDataType.WEIGHT:
          weight = number;
        default:
          break;
      }
    }

    return PlatformHealthSnapshot(
      steps: steps,
      calories: calories,
      distanceMeters: distance,
      heartRate: heartRate,
      sleepMinutes: sleepMinutes,
      oxygenSaturation: oxygen,
      weightKg: weight,
    );
  }

  /// Writes one finished FitSense activity back to the platform store so it
  /// appears in the OS health app and on connected smartwatches.
  Future<bool> writeWorkout({
    required HealthWorkoutActivityType activityType,
    required DateTime start,
    required DateTime end,
    String? title,
    double? calories,
    double? distanceMeters,
  }) async {
    await _ensureConfigured();
    return _health.writeWorkoutData(
      activityType: activityType,
      start: start,
      end: end,
      title: title,
      totalEnergyBurned: calories?.round(),
      totalDistance: distanceMeters?.round(),
    );
  }
}
