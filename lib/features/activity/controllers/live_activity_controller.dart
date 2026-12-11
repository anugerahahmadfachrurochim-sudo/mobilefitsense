import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/activity_models.dart';

class LiveActivityController extends ChangeNotifier {
  LiveActivitySession? _session;
  Timer? _timer;
  StreamSubscription<Position>? _positionSubscription;
  Position? _lastPosition;
  DateTime? _lastTick;

  LiveActivitySession? get session => _session;

  void start(ActivityKind kind) {
    _timer?.cancel();
    final now = DateTime.now();
    _lastTick = now;
    _session = LiveActivitySession(kind: kind, startedAt: now);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _startGps();
    notifyListeners();
  }

  Future<void> _startGps() async {
    if (!await Geolocator.isLocationServiceEnabled()) return;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }
    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
      ),
    ).listen(_onPosition);
  }

  void _onPosition(Position position) {
    final previous = _lastPosition;
    _lastPosition = position;
    if (previous == null) {
      addLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      return;
    }
    if (position.accuracy > 50) return;
    final distance = Geolocator.distanceBetween(
      previous.latitude,
      previous.longitude,
      position.latitude,
      position.longitude,
    );
    final elevation = position.altitude - previous.altitude;
    addLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      distanceMeters: distance > 0 ? distance : 0,
      elevationGainMeters: elevation > 0 ? elevation : 0,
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
    _lastPosition = null;
    _session = null;
    notifyListeners();
    if (current == null) return null;
    return ActivityLogInput(
      kind: current.kind,
      title: current.kind.name,
      startedAt: current.startedAt,
      durationMinutes: current.elapsed.inMinutes,
      calories: current.calories,
      distanceMeters: current.distanceMeters,
      elevationGainMeters: current.elevationGainMeters,
      route: current.route,
    );
  }

  void addLocation({
    required double latitude,
    required double longitude,
    double distanceMeters = 0,
    double elevationGainMeters = 0,
  }) {
    final current = _session;
    if (current == null || current.isPaused) return;
    final route = [
      ...current.route,
      {'latitude': latitude, 'longitude': longitude},
    ];
    _session = current.copyWith(
      distanceMeters: current.distanceMeters + distanceMeters,
      elevationGainMeters: current.elevationGainMeters + elevationGainMeters,
      route: route,
    );
    notifyListeners();
  }

  void _tick() {
    final current = _session;
    final last = _lastTick;
    if (current == null || last == null || current.isPaused) return;
    final now = DateTime.now();
    _lastTick = now;
    _session = current.copyWith(
      elapsed: current.elapsed + now.difference(last),
      calories: (current.elapsed.inSeconds +
              now.difference(last).inSeconds) /
          60 *
          current.caloriesPerMinute,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _positionSubscription?.cancel();
    super.dispose();
  }
}
