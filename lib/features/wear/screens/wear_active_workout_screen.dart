import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/services/wear_device_service.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../activity/activity_labels.dart';
import '../../activity/models/activity_models.dart';
import '../wear_heart_rate_zone.dart';
import '../wear_mode_scope.dart';
import '../wear_scaffold.dart';
import 'wear_workout_summary_screen.dart';

/// Live Wear OS workout recorder tracking elapsed time, heart rate, steps,
/// calories, and optional GPS distance for outdoor activities.
class WearActiveWorkoutScreen extends StatefulWidget {
  const WearActiveWorkoutScreen({
    super.key,
    required this.kind,
    this.deviceService,
  });

  final ActivityKind kind;
  final WearDeviceService? deviceService;

  @override
  State<WearActiveWorkoutScreen> createState() =>
      _WearActiveWorkoutScreenState();
}

class _WearActiveWorkoutScreenState extends State<WearActiveWorkoutScreen> {
  late final WearDeviceService _deviceService =
      widget.deviceService ?? const WearDeviceService();
  late final DateTime _startedAt = DateTime.now().toUtc();

  WearDeviceService? _activeService;
  Timer? _timer;
  StreamSubscription<WearHeartRateReading>? _hrSub;
  StreamSubscription<WearStepReading>? _stepSub;
  StreamSubscription<Position>? _gpsSub;
  Position? _lastPosition;

  bool _paused = false;
  bool _confirmingFinish = false;
  Duration _elapsed = Duration.zero;
  int? _currentBpm;
  int _bpmSum = 0;
  int _bpmCount = 0;
  int _steps = 0;
  double _distanceMeters = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _paused) return;
      setState(() => _elapsed += const Duration(seconds: 1));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _startSensors());
  }

  WearDeviceService get _resolvedService =>
      widget.deviceService ??
      WearModeScope.maybeOf(context)?.deviceService ??
      _deviceService;

  Future<void> _startSensors() async {
    final service = _resolvedService;
    _activeService = service;
    await service.setKeepScreenOn(true);

    try {
      final hrGranted = await service.checkHeartRatePermission() ||
          await service.requestHeartRatePermission();
      if (hrGranted && mounted) {
        _hrSub = service.heartRateStream().listen(
          (reading) {
            if (!mounted || _paused) return;
            if (!isValidWearBpm(reading.bpm)) return;
            setState(() {
              _currentBpm = reading.bpm;
              _bpmSum += reading.bpm;
              _bpmCount++;
            });
          },
          onError: (_) {
            // Workout continues gracefully without BPM.
          },
        );
      }
    } catch (_) {
      // Optional sensor on devices without HR hardware.
    }

    try {
      final actGranted = await service.checkActivityPermission() ||
          await service.requestActivityPermission();
      if (actGranted && mounted) {
        _stepSub = service.stepsStream().listen(
          (reading) {
            if (!mounted || _paused) return;
            setState(() => _steps = reading.delta);
          },
          onError: (_) {
            // Optional sensor.
          },
        );
      }
    } catch (_) {
      // Optional sensor.
    }

    if (widget.kind.isOutdoor) {
      await _startGps();
    }
  }

  Future<void> _startGps() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      if (!mounted) return;
      _gpsSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
        ),
      ).listen(
        (position) {
          if (!mounted || _paused) return;
          final prev = _lastPosition;
          _lastPosition = position;
          if (prev == null) return;
          final delta = Geolocator.distanceBetween(
            prev.latitude,
            prev.longitude,
            position.latitude,
            position.longitude,
          );
          if (delta > 0 && delta < 250) {
            setState(() => _distanceMeters += delta);
          }
        },
        onError: (_) {
          // Outdoor workout continues without GPS distance.
        },
      );
    } catch (_) {
      // GPS unavailable in emulator/tests.
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hrSub?.cancel();
    _stepSub?.cancel();
    _gpsSub?.cancel();
    (_activeService ?? _deviceService).setKeepScreenOn(false);
    super.dispose();
  }

  double get _calories {
    final session = LiveActivitySession(
      kind: widget.kind,
      startedAt: _startedAt,
      elapsed: _elapsed,
    );
    return session.caloriesPerMinute * (_elapsed.inSeconds / 60.0);
  }

  int? get _averageBpm => _bpmCount > 0 ? (_bpmSum / _bpmCount).round() : null;

  String _formatElapsed(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$minutes:$seconds';
    return '$minutes:$seconds';
  }

  void _finish() {
    _timer?.cancel();
    _hrSub?.cancel();
    _stepSub?.cancel();
    _gpsSub?.cancel();
    _resolvedService.setKeepScreenOn(false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => WearWorkoutSummaryScreen(
          kind: widget.kind,
          startedAt: _startedAt,
          elapsed: _elapsed,
          calories: _calories,
          averageHeartRate: _averageBpm,
          distanceMeters: _distanceMeters > 0 ? _distanceMeters : null,
          steps: _steps > 0 ? _steps : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final zoneColor = _currentBpm == null
        ? FitSenseTheme.muted
        : wearHeartRateZoneColor(wearHeartRateZone(_currentBpm!));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() => _confirmingFinish = true);
      },
      child: WearScaffold(
        title: activityKindLabel(widget.kind, l10n),
        children: _confirmingFinish
            ? [
                const SizedBox(height: 10),
                Text(
                  l10n.wearConfirmFinish,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                WearActionButton(
                  label: l10n.wearFinish,
                  icon: Icons.check,
                  backgroundColor: FitSenseTheme.lime,
                  foregroundColor: FitSenseTheme.ink,
                  onPressed: _finish,
                ),
                const SizedBox(height: 6),
                WearActionButton(
                  label: l10n.wearCancel,
                  icon: Icons.close,
                  backgroundColor: FitSenseTheme.darkCard,
                  foregroundColor: Colors.white,
                  onPressed: () => setState(() => _confirmingFinish = false),
                ),
              ]
            : [
                if (_paused)
                  Text(
                    l10n.wearPaused,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: FitSenseTheme.orange,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(
                  _formatElapsed(_elapsed),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 8),
                WearCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _Metric(
                        icon: Icons.favorite,
                        color: zoneColor,
                        value: _currentBpm == null ? '--' : '$_currentBpm',
                        label: 'bpm',
                      ),
                      _Metric(
                        icon: Icons.local_fire_department,
                        color: FitSenseTheme.orange,
                        value: '${_calories.round()}',
                        label: l10n.caloriesUnit,
                      ),
                    ],
                  ),
                ),
                if (widget.kind.isOutdoor || _steps > 0) ...[
                  const SizedBox(height: 6),
                  WearCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (widget.kind.isOutdoor)
                          _Metric(
                            icon: Icons.straighten,
                            color: FitSenseTheme.lime,
                            value: _distanceMeters < 1000
                                ? '${_distanceMeters.round()}m'
                                : (_distanceMeters / 1000).toStringAsFixed(2),
                            label: _distanceMeters < 1000 ? '' : 'km',
                          ),
                        if (_steps > 0)
                          _Metric(
                            icon: Icons.directions_walk,
                            color: FitSenseTheme.lime,
                            value: '$_steps',
                            label: l10n.wearSteps,
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                WearActionButton(
                  label: _paused ? l10n.wearResume : l10n.wearPause,
                  icon: _paused ? Icons.play_arrow : Icons.pause,
                  backgroundColor: FitSenseTheme.orange,
                  foregroundColor: FitSenseTheme.ink,
                  onPressed: () => setState(() => _paused = !_paused),
                ),
                const SizedBox(height: 6),
                WearActionButton(
                  label: l10n.wearFinish,
                  icon: Icons.stop,
                  backgroundColor: FitSenseTheme.darkCard,
                  foregroundColor: Colors.white,
                  onPressed: () => setState(() => _confirmingFinish = true),
                ),
              ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 15),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (label.isNotEmpty)
          Text(
            label,
            style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
          ),
      ],
    );
  }
}
