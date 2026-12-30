import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../../../data/repositories/motion_prediction_repository.dart';

import '../models/activity_models.dart';
import '../models/motion_models.dart';
import '../services/motion_capture_service.dart';
import '../services/on_device_activity_classifier.dart';

/// Live GPS tracker for walking, jogging, running, and cycling.
///
/// Filters noisy fixes, rejects impossible jumps, smooths elevation, records
/// kilometer splits, and never counts a paused segment.
class LiveActivityController extends ChangeNotifier {
  LiveActivityController({MotionCapture? motionCapture})
    : _motionCaptureOverride = motionCapture;

  /// Fixes with a worse accuracy radius are ignored.
  static const maxAccuracyMeters = 50.0;

  LiveActivitySession? _session;
  Timer? _timer;
  StreamSubscription<Position>? _positionSubscription;
  Position? _lastPosition;
  DateTime? _lastTick;
  DateTime? _lastFixAt;
  double _smoothedAltitude = 0;
  bool _hasAltitude = false;
  String _gpsStatus = 'idle';
  OnDeviceActivityPrediction? _motionPrediction;
  final MotionCapture? _motionCaptureOverride;
  late final MotionCapture _motionCapture =
      _motionCaptureOverride ?? MotionCaptureService(onWindow: _onMotionWindow);
  OnDeviceActivityClassifier _motionClassifier =
      const OnDeviceActivityClassifier();
  MotionPredictionRepository? _fallbackPredictor;
  VoidCallback? _disposeMotionModel;
  DateTime? _lastMotionFallbackAt;
  bool _motionFallbackInFlight = false;
  int _motionWindowCounter = 0;

  LiveActivitySession? get session => _session;

  /// `idle`, `starting`, `ready`, `permission_denied`, `service_disabled`,
  /// or `unavailable`.
  String get gpsStatus => _gpsStatus;
  OnDeviceActivityPrediction? get motionPrediction => _motionPrediction;

  void configureMotionModel(
    MotionModelRunner runner, {
    VoidCallback? disposeModel,
  }) {
    _disposeMotionModel?.call();
    _motionClassifier = OnDeviceActivityClassifier(modelRunner: runner);
    _disposeMotionModel = disposeModel;
  }

  /// Connects the backend `/api/activity/fallback-prediction` endpoint so
  /// uncertain on-device motion windows can be classified server-side.
  void configureFallbackPredictor(MotionPredictionRepository? repository) {
    _fallbackPredictor = repository;
  }

  void start(ActivityKind kind) {
    _timer?.cancel();
    final now = DateTime.now();
    _lastTick = now;
    _lastFixAt = null;
    _lastPosition = null;
    _hasAltitude = false;
    _gpsStatus = 'starting';
    _session = LiveActivitySession(kind: kind, startedAt: now);
    _motionPrediction = null;
    _motionCapture.start();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    if (kind.isOutdoor) {
      _startGps();
    } else {
      // Indoor sessions (treadmill, elliptical, stepper) do not need GPS.
      _gpsStatus = 'indoor';
    }
    notifyListeners();
  }

  Future<void> _startGps() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      _gpsStatus = 'service_disabled';
      notifyListeners();
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _gpsStatus = 'permission_denied';
      notifyListeners();
      return;
    }
    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: 3,
          ),
        ).listen(
          _onPosition,
          onError: (_) {
            _gpsStatus = 'unavailable';
            notifyListeners();
          },
        );
  }

  void _onPosition(Position position) {
    final current = _session;
    if (current == null) return;
    // Reject low-accuracy fixes instead of drawing them on the route.
    if (position.accuracy > maxAccuracyMeters) return;

    final now = DateTime.now();
    final previous = _lastPosition;
    if (previous == null) {
      _lastPosition = position;
      _lastFixAt = now;
      _smoothedAltitude = position.altitude;
      _hasAltitude = true;
      _gpsStatus = 'ready';
      addLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        altitude: position.altitude,
      );
      return;
    }

    final seconds = _lastFixAt == null
        ? 0.0
        : now.difference(_lastFixAt!).inMilliseconds / 1000;
    final distance = Geolocator.distanceBetween(
      previous.latitude,
      previous.longitude,
      position.latitude,
      position.longitude,
    );
    final speed = seconds > 0 ? distance / seconds : 0.0;
    final limit = current.kind.isCycling ? 30.0 : 12.0;
    if (seconds > 0 && speed > limit) return; // GPS jump, ignore.

    var gain = 0.0;
    var loss = 0.0;
    if (_hasAltitude) {
      final delta = position.altitude - _smoothedAltitude;
      if (delta.abs() >= 1.0) {
        if (delta > 0) {
          gain = delta;
        } else {
          loss = -delta;
        }
        _smoothedAltitude = position.altitude;
      }
    } else {
      _smoothedAltitude = position.altitude;
      _hasAltitude = true;
    }

    _lastPosition = position;
    _lastFixAt = now;
    _gpsStatus = 'ready';
    addLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      distanceMeters: distance,
      elevationGainMeters: gain,
      elevationLossMeters: loss,
      speedKmh: speed * 3.6,
      altitude: position.altitude,
    );
  }

  void pause() {
    if (_session == null || _session!.isPaused) return;
    _session = _session!.copyWith(isPaused: true);
    _lastTick = DateTime.now();
    notifyListeners();
  }

  void resume() {
    if (_session == null || !_session!.isPaused) return;
    _session = _session!.copyWith(isPaused: false);
    _lastTick = DateTime.now();
    notifyListeners();
  }

  ActivityLogInput? stop() {
    final current = _session;
    _timer?.cancel();
    _timer = null;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _motionCapture.stop();
    _lastPosition = null;
    _lastFixAt = null;
    _gpsStatus = 'idle';
    _session = null;
    notifyListeners();
    if (current == null) return null;
    return ActivityLogInput(
      kind: current.kind,
      title: current.kind.name,
      startedAt: current.startedAt,
      durationMinutes: ((current.elapsed.inSeconds + 59) ~/ 60).clamp(
        1,
        24 * 60,
      ),
      calories: current.calories,
      distanceMeters: current.distanceMeters,
      elevationGainMeters: current.elevationGainMeters,
      route: current.route,
    );
  }

  /// Adds one validated route point. Public so tests and replay can feed the
  /// session without a real GPS stream.
  void addLocation({
    required double latitude,
    required double longitude,
    double distanceMeters = 0,
    double elevationGainMeters = 0,
    double elevationLossMeters = 0,
    double speedKmh = 0,
    double? altitude,
  }) {
    final current = _session;
    if (current == null || current.isPaused) return;

    final point = <String, double>{
      'latitude': latitude,
      'longitude': longitude,
    };
    if (altitude != null) {
      point['altitude'] = altitude;
    }
    final route = [...current.route, point];
    final nextDistance = current.distanceMeters + distanceMeters;

    final splits = [...current.splits];
    final completedKilometers = (nextDistance / 1000).floor();
    while (splits.length < completedKilometers) {
      final covered = splits.fold(Duration.zero, (sum, split) => sum + split);
      final split = current.elapsed - covered;
      splits.add(split.isNegative ? Duration.zero : split);
    }

    _session = current.copyWith(
      distanceMeters: nextDistance,
      elevationGainMeters: current.elevationGainMeters + elevationGainMeters,
      elevationLossMeters: current.elevationLossMeters + elevationLossMeters,
      maxSpeedKmh: speedKmh > current.maxSpeedKmh
          ? speedKmh
          : current.maxSpeedKmh,
      route: route,
      splits: splits,
    );
    notifyListeners();
  }

  void _tick() {
    final current = _session;
    final last = _lastTick;
    if (current == null || last == null || current.isPaused) return;
    final now = DateTime.now();
    _lastTick = now;
    final elapsed = current.elapsed + now.difference(last);
    _session = current.copyWith(
      elapsed: elapsed,
      calories: elapsed.inSeconds / 60 * current.caloriesPerMinute,
    );
    notifyListeners();
  }

  void _onMotionWindow(MotionWindow window) {
    final local = _motionClassifier.classify(window);
    _motionPrediction = local;
    notifyListeners();
    final predictor = _fallbackPredictor;
    final now = DateTime.now();
    final fallbackDue =
        _lastMotionFallbackAt == null ||
        now.difference(_lastMotionFallbackAt!) >= const Duration(seconds: 5);
    if (predictor != null &&
        !_motionFallbackInFlight &&
        fallbackDue &&
        (local.isUnknown || local.confidence < 0.55)) {
      _lastMotionFallbackAt = now;
      unawaited(_predictMotionFallback(predictor, window));
    }
  }

  Future<void> _predictMotionFallback(
    MotionPredictionRepository predictor,
    MotionWindow window,
  ) async {
    _motionFallbackInFlight = true;
    try {
      final windowId =
          'win_${DateTime.now().millisecondsSinceEpoch}_${_motionWindowCounter++}';
      final samples = [
        for (final sample in window.samples)
          {
            'accelerometerX': sample.accelerometerX,
            'accelerometerY': sample.accelerometerY,
            'accelerometerZ': sample.accelerometerZ,
            'gyroscopeX': sample.gyroscopeX,
            'gyroscopeY': sample.gyroscopeY,
            'gyroscopeZ': sample.gyroscopeZ,
          },
      ];
      final response = await predictor.predictFallback(
        windowId: windowId,
        samples: samples,
      );
      if (_session == null) return;
      final activityRaw = response['activity']?.toString();
      final confidence = (response['confidence'] as num?)?.toDouble();
      if (activityRaw == null || confidence == null) return;
      final kind = ActivityKind.values.firstWhere(
        (candidate) => candidate.apiValue == activityRaw || candidate.name == activityRaw,
        orElse: () => ActivityKind.other,
      );
      _motionPrediction = OnDeviceActivityPrediction(
        kind: kind,
        confidence: confidence.clamp(0.0, 1.0).toDouble(),
        source: response['source']?.toString() ?? 'backend_fallback',
        isUnknown: false,
        modelVersion: response['modelVersion']?.toString() ?? 'backend-fallback-v1',
      );
      notifyListeners();
    } catch (_) {
      // Keep the on-device prediction when the fallback service is offline.
    } finally {
      _motionFallbackInFlight = false;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _positionSubscription?.cancel();
    _motionCapture.dispose();
    _disposeMotionModel?.call();
    super.dispose();
  }
}
