import 'package:flutter/foundation.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/services/platform_health_service.dart';
import '../../home/models/home_model.dart';
import '../../wear/services/wear_local_store.dart';

/// Merged daily summary for the phone dashboard, shaped like the summary cards
/// in Apple Health (Kesehatan) and Google Fit.
///
/// Values are merged from three sources, in priority order:
/// 1. Today's platform health store (Health Connect / Apple Health), which is
///    where Wear OS watches sync steps, sleep, heart rate, SpO2 and distance.
/// 2. The snapshot cached locally by [WearLocalStore].
/// 3. The daily summary previously published over the Wear OS Data Layer.
///
/// Missing fields fall back to [HomeModel] only when real backend values exist.
/// No template target or fabricated timestamp is invented.
class WatchSummaryData {
  const WatchSummaryData({
    this.steps,
    this.sleepMinutes,
    this.distanceMeters,
    this.oxygenSaturation,
    this.heartRate,
    this.calories,
    this.activeMinutes,
    this.weightKg,
    this.activeMinuteTarget = 0,
    this.calorieTarget = 0,
    this.stepTarget = 0,
    this.fromWatch = false,
    this.updatedAt,
  });

  final int? steps;
  final int? sleepMinutes;
  final double? distanceMeters;
  final double? oxygenSaturation;
  final int? heartRate;
  final double? calories;
  final int? activeMinutes;
  final double? weightKg;
  final int activeMinuteTarget;
  final int calorieTarget;
  final int stepTarget;

  /// True when at least one value came from the watch / platform health store.
  final bool fromWatch;
  final DateTime? updatedAt;

  bool get hasSteps => (steps ?? 0) > 0;
  bool get hasSleep => (sleepMinutes ?? 0) > 0;
  bool get hasDistance => (distanceMeters ?? 0) > 0;
  bool get hasOxygen => oxygenSaturation != null;
  bool get hasHeartRate => (heartRate ?? 0) > 0;
  bool get hasCalories => (calories ?? 0) > 0;
  bool get hasActiveMinutes => (activeMinutes ?? 0) > 0;
  bool get hasWeight => (weightKg ?? 0) > 0;

  bool get isEmpty =>
      !hasSteps &&
      !hasSleep &&
      !hasDistance &&
      !hasOxygen &&
      !hasHeartRate &&
      !hasCalories &&
      !hasActiveMinutes &&
      !hasWeight;

  /// Fields published to `/fitsense/state/summary` for the watch companion.
  Map<String, dynamic> toSummaryPayload() {
    return {
      if (hasSteps) 'steps': steps,
      if (hasSleep) 'sleepMinutes': sleepMinutes,
      if (hasDistance) 'distanceMeters': distanceMeters,
      if (hasOxygen) 'oxygenSaturation': oxygenSaturation,
      if (hasHeartRate) 'averageHeartRate': heartRate,
      if (hasCalories) 'platformCalories': calories,
      if (weightKg != null) 'weightKg': weightKg,
      if (activeMinuteTarget > 0) 'activeMinuteTarget': activeMinuteTarget,
      if (calorieTarget > 0) 'calorieTarget': calorieTarget,
      if (stepTarget > 0) 'stepTarget': stepTarget,
    };
  }
}

/// Loads and merges today's watch summary without ever prompting for
/// permissions. All platform calls are best-effort and guarded so widget
/// tests and devices without Health Connect keep working.
Future<WatchSummaryData> loadWatchSummary({
  required AppBindings bindings,
  HomeModel? home,
  WearLocalStore? localStore,
  PlatformHealthService? healthService,
  DateTime? now,
}) async {
  final store = localStore ?? WearLocalStore();

  var local = const WearLocalSummary();
  try {
    local = await store.loadSummary();
  } catch (_) {
    // SharedPreferences unavailable; fall back to other sources.
  }

  Map<String, dynamic>? companion;
  try {
    companion = await bindings.wearSyncRepository.readSummary();
  } catch (_) {
    // Wear OS Data Layer unavailable on this device.
  }

  PlatformHealthSnapshot? platform;
  final isMobile =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (isMobile) {
    try {
      final service = healthService ?? bindings.platformHealthService;
      final available = await service.isAvailable();
      if (available && await service.hasReadAccess()) {
        final snapshot = await service.readToday(now: now);
        if (!snapshot.isEmpty) platform = snapshot;
      }
    } catch (_) {
      // Health Connect / HealthKit missing or permission not granted.
    }
  }

  if (platform != null) {
    try {
      await store.savePlatformSnapshot(
        steps: platform.steps > 0 ? platform.steps : null,
        sleepMinutes: platform.sleepMinutes > 0
            ? platform.sleepMinutes
            : null,
        distanceMeters: platform.distanceMeters > 0
            ? platform.distanceMeters
            : null,
        oxygenSaturation: platform.oxygenSaturation,
        calories: platform.calories > 0 ? platform.calories : null,
        heartRate: platform.heartRate,
        weightKg: platform.weightKg,
      );
    } catch (_) {
      // Persisting the snapshot is best-effort.
    }
  }

  int? positiveInt(List<int?> values) {
    for (final value in values) {
      if (value != null && value > 0) return value;
    }
    return null;
  }

  double? positiveDouble(List<double?> values) {
    for (final value in values) {
      if (value != null && value > 0) return value;
    }
    return null;
  }

  final companionSteps = optionalInt(companion?['steps']);
  final companionSleep = optionalInt(companion?['sleepMinutes']);
  final companionDistance = optionalDouble(companion?['distanceMeters']);
  final companionOxygen = optionalDouble(companion?['oxygenSaturation']);
  final companionHeartRate = positiveInt([
    optionalInt(companion?['heartRate']),
    optionalInt(companion?['averageHeartRate']),
  ]);
  final companionCalories = positiveDouble([
    optionalDouble(companion?['platformCalories']),
  ]);
  final companionWeight = optionalDouble(companion?['weightKg']);
  final companionUpdatedAt = DateTime.tryParse(
    companion?['updatedAt']?.toString() ?? '',
  );

  final steps = positiveInt([platform?.steps, local.steps, companionSteps]);
  final sleepMinutes = positiveInt([
    platform?.sleepMinutes,
    local.sleepMinutes,
    companionSleep,
  ]);
  final distanceMeters = positiveDouble([
    platform?.distanceMeters,
    local.distanceMeters,
    companionDistance,
  ]);
  final oxygenSaturation =
      platform?.oxygenSaturation ??
      local.oxygenSaturation ??
      companionOxygen;
  final weightKg =
      platform?.weightKg ?? local.weightKg ?? companionWeight;
  final fromWatch =
      platform != null || local.hasPlatformSnapshot || companion != null;

  final watchHeartRate = positiveInt([
    platform?.heartRate,
    local.platformHeartRate,
    local.lastHeartRate,
    companionHeartRate,
  ]);
  final heartRate =
      watchHeartRate ?? ((home?.averageHeartRate ?? 0) > 0
          ? home!.averageHeartRate
          : null);

  final watchCalories = positiveDouble([
    platform?.calories,
    local.platformCalories,
    companionCalories,
  ]);
  final calories =
      watchCalories ?? ((home?.caloriesBurned ?? 0) > 0
          ? home!.caloriesBurned
          : (local.caloriesBurned > 0 ? local.caloriesBurned : null));

  final activeMinutes = positiveInt([
    home?.activeMinutes,
    local.activeMinutes,
    optionalInt(companion?['activeMinutes']),
  ]);

  final activeMinuteTarget =
      positiveInt([
        home?.activeMinuteTarget,
        optionalInt(companion?['activeMinuteTarget']),
      ]) ??
      0;
  final calorieTarget =
      positiveInt([
        home?.calorieTarget,
        optionalInt(companion?['calorieTarget']),
      ]) ??
      0;
  final stepTarget = positiveInt([optionalInt(companion?['stepTarget'])]) ?? 0;

  return WatchSummaryData(
    steps: steps,
    sleepMinutes: sleepMinutes,
    distanceMeters: distanceMeters,
    oxygenSaturation: oxygenSaturation,
    heartRate: heartRate,
    calories: calories,
    activeMinutes: activeMinutes,
    weightKg: weightKg,
    activeMinuteTarget: activeMinuteTarget,
    calorieTarget: calorieTarget,
    stepTarget: stepTarget,
    fromWatch: fromWatch,
    updatedAt:
        local.snapshotSavedAt ??
        companionUpdatedAt ??
        (fromWatch ? (now ?? DateTime.now()) : null),
  );
}

int? optionalInt(Object? value) => (value as num?)?.toInt();

double? optionalDouble(Object? value) => (value as num?)?.toDouble();
