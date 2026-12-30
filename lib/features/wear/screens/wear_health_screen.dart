import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../data/services/platform_health_service.dart';
import '../../../data/services/wear_device_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../body_metrics/models/body_metric_models.dart';
import '../../health/models/health_model.dart';
import '../../home/models/home_model.dart';
import '../services/wear_local_store.dart';
import '../wear_heart_rate_zone.dart';
import '../wear_mode_scope.dart';
import '../wear_scaffold.dart';
import 'wear_heart_rate_screen.dart';

enum _WatchHealthSource { healthConnect, sensor, fitSense, phone, localWatch }

class _WatchHealthViewData {
  const _WatchHealthViewData({
    this.steps = 0,
    this.calories = 0,
    this.distanceMeters = 0,
    this.activeMinutes = 0,
    this.heartRate,
    this.restingHeartRate,
    this.sleepMinutes = 0,
    this.oxygenSaturation,
    this.weightKg,
    this.heightCm,
    this.bmi,
    this.sources = const {},
    this.hasUploadableWatchData = false,
    this.uploadHeartRate,
    this.uploadWeightKg,
    this.uploadSleepMinutes,
    this.uploadOxygenSaturation,
    this.uploadSteps,
    this.uploadCalories,
    this.uploadDistanceMeters,
  });

  final int steps;
  final double calories;
  final double distanceMeters;
  final int activeMinutes;
  final int? heartRate;
  final int? restingHeartRate;
  final int sleepMinutes;
  final double? oxygenSaturation;
  final double? weightKg;
  final double? heightCm;
  final double? bmi;
  final Set<_WatchHealthSource> sources;

  /// True when at least one reading came from the watch sensors, local store,
  /// Health Connect, or paired phone (as opposed to only echoing existing
  /// backend records).
  final bool hasUploadableWatchData;
  final int? uploadHeartRate;
  final double? uploadWeightKg;
  final int? uploadSleepMinutes;
  final double? uploadOxygenSaturation;
  final int? uploadSteps;
  final double? uploadCalories;
  final double? uploadDistanceMeters;

  bool get isEmpty =>
      steps <= 0 &&
      calories <= 0 &&
      distanceMeters <= 0 &&
      activeMinutes <= 0 &&
      (heartRate ?? 0) <= 0 &&
      (restingHeartRate ?? 0) <= 0 &&
      sleepMinutes <= 0 &&
      oxygenSaturation == null &&
      (weightKg ?? 0) <= 0 &&
      (bmi ?? 0) <= 0;
}

/// Multi-source Body Health dashboard on Wear OS.
///
/// Combines real data from:
/// - FitSense backend (using the linked Google/Firebase watch token)
/// - Paired phone Wear OS Data Layer summary
/// - Direct watch heart-rate sensor (`Sensor.TYPE_HEART_RATE`)
/// - Local watch storage (`WearLocalStore`)
/// - Health Connect (when actually available on the device)
class WearHealthScreen extends StatefulWidget {
  const WearHealthScreen({
    super.key,
    this.healthService,
    this.deviceService,
    this.localStore,
  });

  final PlatformHealthService? healthService;
  final WearDeviceService? deviceService;
  final WearLocalStore? localStore;

  @override
  State<WearHealthScreen> createState() => _WearHealthScreenState();
}

class _WearHealthScreenState extends State<WearHealthScreen> {
  late final PlatformHealthService _health =
      widget.healthService ?? PlatformHealthService();
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();

  _WatchHealthViewData? _data;
  bool _loading = false;
  bool _sending = false;
  String? _statusMessage;
  bool _statusIsError = false;
  StreamSubscription<WearHeartRateReading>? _hrSub;

  WearDeviceService get _deviceService =>
      widget.deviceService ??
      WearModeScope.maybeOf(context)?.deviceService ??
      const WearDeviceService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readHealth(promptPermissions: false, sampleSensors: true);
    });
  }

  @override
  void dispose() {
    _hrSub?.cancel();
    super.dispose();
  }

  User? _currentUser() {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  void _setStatus(String message, {bool isError = false}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _statusIsError = isError;
    });
  }

  Future<int?> _sampleLiveHeartRate({required bool promptPermissions}) async {
    final service = _deviceService;
    try {
      final info = await service.getDeviceInfo();
      if (!info.hasHeartRateSensor) return null;
      var granted = await service.checkHeartRatePermission();
      if (!granted && promptPermissions) {
        granted = await service.requestHeartRatePermission();
      }
      if (!granted) return null;

      final completer = Completer<int?>();
      _hrSub?.cancel();
      _hrSub = service.heartRateStream().listen(
        (reading) {
          if (isValidWearBpm(reading.bpm) && !completer.isCompleted) {
            completer.complete(reading.bpm);
          }
        },
        onError: (_) {
          if (!completer.isCompleted) completer.complete(null);
        },
        onDone: () {
          if (!completer.isCompleted) completer.complete(null);
        },
      );
      final bpm = await completer.future.timeout(
        const Duration(milliseconds: 2500),
        onTimeout: () => null,
      );
      final sub = _hrSub;
      _hrSub = null;
      if (sub != null) unawaited(sub.cancel());
      if (bpm != null && isValidWearBpm(bpm)) {
        await _localStore.recordLocalBpm(bpm);
        return bpm;
      }
    } catch (_) {
      // Optional direct hardware sensor read.
    } finally {
      final sub = _hrSub;
      _hrSub = null;
      if (sub != null) unawaited(sub.cancel());
    }
    return null;
  }

  Future<PlatformHealthSnapshot?> _readPlatformHealth({
    required bool promptPermissions,
  }) async {
    try {
      final available = await _health.isAvailable();
      if (!available) return null;
      var granted = await _health.hasReadAccess();
      if (!granted && promptPermissions) {
        granted = await _health.requestAccess();
      }
      if (!granted) return null;
      final snapshot = await _health.readToday();
      if (snapshot.isEmpty &&
          snapshot.oxygenSaturation == null &&
          snapshot.weightKg == null) {
        return null;
      }
      await _localStore.savePlatformSnapshot(
        steps: snapshot.steps > 0 ? snapshot.steps : null,
        sleepMinutes: snapshot.sleepMinutes > 0 ? snapshot.sleepMinutes : null,
        distanceMeters:
            snapshot.distanceMeters > 0 ? snapshot.distanceMeters : null,
        oxygenSaturation: snapshot.oxygenSaturation,
        calories: snapshot.calories > 0 ? snapshot.calories : null,
        heartRate: snapshot.heartRate,
        weightKg: snapshot.weightKg,
      );
      return snapshot;
    } catch (_) {
      // Health Connect is optional and absent on most Wear OS devices.
      return null;
    }
  }

  Future<void> _readHealth({
    required bool promptPermissions,
    required bool sampleSensors,
  }) async {
    if (_loading) return;
    final bindings = AppBindingsScope.maybeOf(context);
    setState(() {
      _loading = true;
      _statusMessage = null;
      _statusIsError = false;
    });

    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final sleepWindowStart = midnight.subtract(const Duration(hours: 8));

    final localFuture = _safe(() => _localStore.loadSummary());
    final platformFuture = _readPlatformHealth(
      promptPermissions: promptPermissions,
    );
    final sensorBpmFuture = sampleSensors
        ? _sampleLiveHeartRate(promptPermissions: promptPermissions)
        : Future<int?>.value(null);
    final companionFuture = bindings == null
        ? Future<Map<String, dynamic>?>.value(null)
        : _safe(() => bindings.wearSyncRepository.readSummary());
    final linkedFuture = _safe(() => _localStore.loadLinkedAccount());

    final user = _currentUser();
    final linked = await linkedFuture;
    final isAuthenticated = user != null || (linked != null && linked.isValid);

    HomeModel? home;
    HealthSummaryModel? healthSummary;
    List<HealthMeasurementModel> measurements = const [];
    BodyProfile? bodyProfile;

    if (bindings != null && isAuthenticated) {
      final results = await Future.wait<Object?>([
        _safe(() async {
          try {
            return await bindings.homeRepository.getHome();
          } catch (_) {
            return (await bindings.homeRepository.getHomeCached()).data;
          }
        }),
        _safe(() => bindings.healthApi.getSummary()),
        _safe(() => bindings.healthApi.getMeasurements(limit: 50)),
        _safe(() => bindings.bodyProfileRepository.get()),
      ]);
      home = results[0] as HomeModel?;
      healthSummary = results[1] as HealthSummaryModel?;
      measurements =
          (results[2] as List<HealthMeasurementModel>?) ?? const [];
      bodyProfile = results[3] as BodyProfile?;
    }

    final local = (await localFuture) ?? const WearLocalSummary();
    final platform = await platformFuture;
    final sensorBpm = await sensorBpmFuture;
    final companion = await companionFuture;

    // Extract latest measurements per metric from the FitSense backend.
    int? backendSteps;
    int? backendSleep;
    double? backendDistance;
    double? backendCalories;
    int? backendHeartRate;
    int? backendRestingHr;
    double? backendSpo2;
    double? backendWeight;

    for (final m in measurements) {
      if (m.value <= 0) continue;
      final recordedAt = m.recordedAt?.toLocal();
      final isToday = recordedAt == null || !recordedAt.isBefore(midnight);
      final isSleepWindow =
          recordedAt == null || !recordedAt.isBefore(sleepWindowStart);
      switch (m.metric) {
        case 'steps':
          if (backendSteps == null && isToday) backendSteps = m.value.round();
        case 'calories':
          if (backendCalories == null && isToday) backendCalories = m.value;
        case 'distance_meters':
          if (backendDistance == null && isToday) backendDistance = m.value;
        case 'sleep_minutes':
          if (backendSleep == null && isSleepWindow) {
            backendSleep = m.value.round();
          }
        case 'heart_rate':
          backendHeartRate ??= m.value.round();
        case 'resting_heart_rate':
          backendRestingHr ??= m.value.round();
        case 'oxygen_saturation':
          backendSpo2 ??= m.value <= 1 ? m.value * 100 : m.value;
        case 'weight':
          backendWeight ??= m.value;
      }
    }

    final companionSteps = _optInt(companion?['steps']);
    final companionSleep = _optInt(companion?['sleepMinutes']);
    final companionDistance = _optDouble(companion?['distanceMeters']);
    final companionOxygen = _optDouble(companion?['oxygenSaturation']);
    final companionHr = _firstPositiveInt([
      _optInt(companion?['heartRate']),
      _optInt(companion?['averageHeartRate']),
    ]);
    final companionCalories = _firstPositiveDouble([
      _optDouble(companion?['platformCalories']),
      _optDouble(companion?['caloriesBurned']),
    ]);
    final companionActiveMin = _optInt(companion?['activeMinutes']);
    final companionWeight = _optDouble(companion?['weightKg']);
    final companionHeight = _optDouble(companion?['heightCm']);

    final steps = _firstPositiveInt([
          platform?.steps,
          local.steps,
          companionSteps,
          backendSteps,
        ]) ??
        0;
    final sleepMinutes = _firstPositiveInt([
          platform?.sleepMinutes,
          local.sleepMinutes,
          companionSleep,
          backendSleep,
        ]) ??
        0;
    final distanceMeters = _firstPositiveDouble([
          platform?.distanceMeters,
          local.distanceMeters,
          companionDistance,
          backendDistance,
        ]) ??
        0;
    final oxygenSaturation =
        platform?.oxygenSaturation ??
        local.oxygenSaturation ??
        companionOxygen ??
        backendSpo2;
    final heartRate = _firstPositiveInt([
      sensorBpm,
      platform?.heartRate,
      local.platformHeartRate,
      local.lastHeartRate,
      companionHr,
      healthSummary?.averageHeartRate,
      backendHeartRate,
      home?.averageHeartRate,
    ]);
    final restingHeartRate = _firstPositiveInt([
      healthSummary?.restingHeartRate,
      backendRestingHr,
    ]);
    final calories = _firstPositiveDouble([
          platform?.calories,
          local.platformCalories,
          local.caloriesBurned,
          companionCalories,
          backendCalories,
          home?.caloriesBurned,
        ]) ??
        0;
    final activeMinutes = _firstPositiveInt([
          home?.activeMinutes,
          companionActiveMin,
          local.activeMinutes,
        ]) ??
        0;
    final weightKg = _firstPositiveDouble([
      platform?.weightKg,
      local.weightKg,
      bodyProfile?.weightKg,
      backendWeight,
      companionWeight,
      home?.weightKg,
    ]);
    final heightCm = _firstPositiveDouble([
      bodyProfile?.heightCm,
      companionHeight,
      home?.heightCm,
    ]);
    final bmi = _firstPositiveDouble([
      bodyProfile?.bmi,
      home?.bmi,
      if (weightKg != null && heightCm != null && heightCm > 0)
        weightKg / ((heightCm / 100) * (heightCm / 100)),
    ]);

    final sources = <_WatchHealthSource>{
      if (platform != null) _WatchHealthSource.healthConnect,
      if (sensorBpm != null) _WatchHealthSource.sensor,
      if (local.hasPlatformSnapshot ||
          local.lastHeartRate != null ||
          local.activeMinutes > 0 ||
          local.caloriesBurned > 0)
        _WatchHealthSource.localWatch,
      if (companion != null &&
          ((companionSteps ?? 0) > 0 ||
              (companionSleep ?? 0) > 0 ||
              (companionDistance ?? 0) > 0 ||
              companionOxygen != null ||
              (companionHr ?? 0) > 0 ||
              (companionCalories ?? 0) > 0 ||
              (companionActiveMin ?? 0) > 0 ||
              (companionWeight ?? 0) > 0))
        _WatchHealthSource.phone,
      if (home != null ||
          healthSummary != null ||
          measurements.isNotEmpty ||
          bodyProfile != null)
        _WatchHealthSource.fitSense,
    };

    // Prepare uploadable snapshot only from local/sensor/Health Connect/phone
    // sources so displaying backend records doesn't create duplicate rows.
    final uploadHeartRate = _firstPositiveInt([
      sensorBpm,
      platform?.heartRate,
      local.platformHeartRate,
      local.lastHeartRate,
      companionHr,
    ]);
    final uploadWeightKg = _firstPositiveDouble([
      platform?.weightKg,
      local.weightKg,
    ]);
    final uploadSleepMinutes = _firstPositiveInt([
      platform?.sleepMinutes,
      local.sleepMinutes,
      companionSleep,
    ]);
    final uploadOxygenSaturation =
        platform?.oxygenSaturation ??
        local.oxygenSaturation ??
        companionOxygen;
    final uploadSteps = _firstPositiveInt([
      platform?.steps,
      local.steps,
      companionSteps,
    ]);
    final uploadCalories = _firstPositiveDouble([
      platform?.calories,
      local.platformCalories,
      local.caloriesBurned,
    ]);
    final uploadDistanceMeters = _firstPositiveDouble([
      platform?.distanceMeters,
      local.distanceMeters,
      companionDistance,
    ]);

    final hasUploadableWatchData =
        uploadHeartRate != null ||
        uploadWeightKg != null ||
        uploadSleepMinutes != null ||
        uploadOxygenSaturation != null ||
        uploadSteps != null ||
        uploadCalories != null ||
        uploadDistanceMeters != null;

    if (!mounted) return;
    setState(() {
      _data = _WatchHealthViewData(
        steps: steps,
        calories: calories,
        distanceMeters: distanceMeters,
        activeMinutes: activeMinutes,
        heartRate: heartRate,
        restingHeartRate: restingHeartRate,
        sleepMinutes: sleepMinutes,
        oxygenSaturation: oxygenSaturation,
        weightKg: weightKg,
        heightCm: heightCm,
        bmi: bmi,
        sources: sources,
        hasUploadableWatchData: hasUploadableWatchData,
        uploadHeartRate: uploadHeartRate,
        uploadWeightKg: uploadWeightKg,
        uploadSleepMinutes: uploadSleepMinutes,
        uploadOxygenSaturation: uploadOxygenSaturation,
        uploadSteps: uploadSteps,
        uploadCalories: uploadCalories,
        uploadDistanceMeters: uploadDistanceMeters,
      );
      _loading = false;
    });
  }

  Future<void> _sendToFitSense() async {
    final data = _data;
    final bindings = AppBindingsScope.maybeOf(context);
    final l10n = AppLocalizations.of(context);
    if (data == null || !data.hasUploadableWatchData || _sending) return;

    final user = _currentUser();
    final linked = await _localStore.loadLinkedAccount();
    final isAuthenticated = user != null || (linked != null && linked.isValid);
    final ownerUid = user?.uid ?? linked?.uid ?? '';
    final now = DateTime.now().toUtc();

    if (bindings == null || !isAuthenticated) {
      await _localStore.saveHealthSnapshot(
        measuredAt: now,
        heartRate: data.uploadHeartRate,
        weightKg: data.uploadWeightKg,
        sleepMinutes: data.uploadSleepMinutes,
        oxygenSaturation: data.uploadOxygenSaturation,
        steps: data.uploadSteps,
        calories: data.uploadCalories,
        distanceMeters: data.uploadDistanceMeters,
      );
      _setStatus(l10n.wearWorkoutQueued);
      return;
    }

    setState(() {
      _sending = true;
      _statusMessage = null;
      _statusIsError = false;
    });
    try {
      final result = await bindings.healthApi.submitMeasurement(
        measuredAt: now,
        heartRate: data.uploadHeartRate,
        weightKg: data.uploadWeightKg,
        sleepMinutes: data.uploadSleepMinutes,
        oxygenSaturation: data.uploadOxygenSaturation,
        steps: data.uploadSteps,
        calories: data.uploadCalories,
        distanceMeters: data.uploadDistanceMeters,
        source: 'wearable',
      );
      _setStatus(result.queued ? l10n.wearWorkoutQueued : l10n.wearHrSaved);
    } catch (_) {
      await _localStore.saveHealthSnapshot(
        measuredAt: now,
        heartRate: data.uploadHeartRate,
        weightKg: data.uploadWeightKg,
        sleepMinutes: data.uploadSleepMinutes,
        oxygenSaturation: data.uploadOxygenSaturation,
        steps: data.uploadSteps,
        calories: data.uploadCalories,
        distanceMeters: data.uploadDistanceMeters,
        ownerUid: ownerUid,
      );
      _setStatus(l10n.wearWorkoutQueued);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _openMeasureHeartRate() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => WearHeartRateScreen(
          deviceService: _deviceService,
          localStore: _localStore,
        ),
      ),
    );
    if (!mounted) return;
    await _readHealth(promptPermissions: false, sampleSensors: false);
  }

  String _formatSleep(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return '${h}h ${m}m';
  }

  String _sourcesLabel(Set<_WatchHealthSource> sources, AppLocalizations l10n) {
    final names = sources
        .map(
          (source) => switch (source) {
            _WatchHealthSource.healthConnect => l10n.wearSourceHealthConnect,
            _WatchHealthSource.sensor => l10n.wearSourceSensor,
            _WatchHealthSource.fitSense => l10n.wearSourceFitSense,
            _WatchHealthSource.phone => l10n.wearSourcePhone,
            _WatchHealthSource.localWatch => l10n.wearSourceWatchLocal,
          },
        )
        .join(' • ');
    return '${l10n.wearSources}: $names';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = _data;

    return WearScaffold(
      title: l10n.wearBodyHealth,
      showBackButton: true,
      children: [
        if (_loading && (data == null || data.isEmpty))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: FitSenseTheme.lime,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.wearReadingHealth,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: FitSenseTheme.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          )
        else if (data == null || data.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                Text(
                  l10n.wearHealthEmpty,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.wearHealthSyncHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: FitSenseTheme.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          )
        else ...[
          if (data.sources.isNotEmpty) ...[
            Text(
              _sourcesLabel(data.sources, l10n),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: FitSenseTheme.lime,
                fontSize: 9,
              ),
            ),
            const SizedBox(height: 6),
          ],
          if (data.steps > 0) ...[
            _StatTile(
              icon: Icons.directions_walk,
              color: FitSenseTheme.lime,
              label: l10n.wearSteps,
              value: '${data.steps}',
            ),
            const SizedBox(height: 6),
          ],
          if (data.heartRate != null && data.heartRate! > 0) ...[
            _StatTile(
              icon: Icons.favorite,
              color: wearHeartRateZoneColor(wearHeartRateZone(data.heartRate!)),
              label: l10n.wearHeartRate,
              value:
                  '${data.heartRate} bpm · ${wearHeartRateZoneLabel(wearHeartRateZone(data.heartRate!), l10n)}',
            ),
            const SizedBox(height: 6),
          ],
          if (data.restingHeartRate != null &&
              data.restingHeartRate! > 0 &&
              data.restingHeartRate != data.heartRate) ...[
            _StatTile(
              icon: Icons.monitor_heart_outlined,
              color: Colors.redAccent,
              label: l10n.wearRestingHr,
              value: '${data.restingHeartRate} bpm',
            ),
            const SizedBox(height: 6),
          ],
          if (data.activeMinutes > 0) ...[
            _StatTile(
              icon: Icons.timer_outlined,
              color: FitSenseTheme.lime,
              label: l10n.wearActiveMinutes,
              value: '${data.activeMinutes} min',
            ),
            const SizedBox(height: 6),
          ],
          if (data.calories > 0) ...[
            _StatTile(
              icon: Icons.local_fire_department,
              color: FitSenseTheme.orange,
              label: l10n.wearCalories,
              value: '${data.calories.round()} ${l10n.caloriesUnit}',
            ),
            const SizedBox(height: 6),
          ],
          if (data.sleepMinutes > 0) ...[
            _StatTile(
              icon: Icons.bedtime_outlined,
              color: Colors.lightBlueAccent,
              label: l10n.wearSleep,
              value: _formatSleep(data.sleepMinutes),
            ),
            const SizedBox(height: 6),
          ],
          if (data.distanceMeters > 0) ...[
            _StatTile(
              icon: Icons.straighten,
              color: FitSenseTheme.lime,
              label: l10n.wearDistance,
              value: '${(data.distanceMeters / 1000).toStringAsFixed(2)} km',
            ),
            const SizedBox(height: 6),
          ],
          if (data.oxygenSaturation != null) ...[
            _StatTile(
              icon: Icons.air,
              color: Colors.cyanAccent,
              label: l10n.wearSpo2,
              value: '${data.oxygenSaturation!.round()}%',
            ),
            const SizedBox(height: 6),
          ],
          if (data.weightKg != null && data.weightKg! > 0) ...[
            _StatTile(
              icon: Icons.monitor_weight_outlined,
              color: Colors.white70,
              label: l10n.wearWeight,
              value: '${data.weightKg!.toStringAsFixed(1)} kg',
            ),
            const SizedBox(height: 6),
          ],
          if (data.bmi != null && data.bmi! > 0) ...[
            _StatTile(
              icon: Icons.accessibility_new,
              color: Colors.amberAccent,
              label: l10n.wearBmi,
              value: data.bmi!.toStringAsFixed(1),
            ),
            const SizedBox(height: 6),
          ],
        ],
        if (_statusMessage != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              _statusMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _statusIsError
                    ? const Color(0xFFFF453A)
                    : FitSenseTheme.lime,
                fontSize: 10,
                height: 1.3,
              ),
            ),
          ),
        ],
        WearActionButton(
          label: l10n.wearHealthRefresh,
          icon: Icons.refresh,
          onPressed: _loading
              ? null
              : () => _readHealth(promptPermissions: true, sampleSensors: true),
        ),
        const SizedBox(height: 6),
        WearActionButton(
          label: l10n.wearMeasureHr,
          icon: Icons.favorite,
          backgroundColor: FitSenseTheme.darkCard,
          foregroundColor: Colors.white,
          onPressed: _openMeasureHeartRate,
        ),
        if (data != null && data.hasUploadableWatchData) ...[
          const SizedBox(height: 6),
          WearActionButton(
            label: l10n.wearHealthSend,
            icon: Icons.cloud_upload_outlined,
            backgroundColor: FitSenseTheme.lime,
            foregroundColor: FitSenseTheme.ink,
            onPressed: _sending ? null : _sendToFitSense,
          ),
        ],
        const SizedBox(height: 8),
        Text(
          l10n.wearMedicalDisclaimer,
          textAlign: TextAlign.center,
          style: const TextStyle(color: FitSenseTheme.muted, fontSize: 9),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return WearCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: FitSenseTheme.muted,
                    fontSize: 10,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<T?> _safe<T>(Future<T?> Function() action) async {
  try {
    return await action();
  } catch (_) {
    return null;
  }
}

int? _optInt(Object? value) => (value as num?)?.toInt();

double? _optDouble(Object? value) => (value as num?)?.toDouble();

int? _firstPositiveInt(List<int?> values) {
  for (final value in values) {
    if (value != null && value > 0) return value;
  }
  return null;
}

double? _firstPositiveDouble(List<double?> values) {
  for (final value in values) {
    if (value != null && value > 0) return value;
  }
  return null;
}
