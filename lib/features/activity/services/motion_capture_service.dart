import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

import '../models/motion_models.dart';

typedef MotionWindowHandler = void Function(MotionWindow window);

abstract interface class MotionCapture {
  void start();
  void stop();
  void dispose();
}

/// Captures synchronized-enough phone motion samples and emits fixed windows.
class MotionCaptureService implements MotionCapture {
  MotionCaptureService({required this.onWindow, this.windowSize = 100});

  final MotionWindowHandler onWindow;
  final int windowSize;
  final List<MotionSample> _samples = [];
  StreamSubscription<UserAccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  GyroscopeEvent? _latestGyroscope;

  @override
  void start() {
    stop();
    _gyroscopeSubscription = gyroscopeEventStream().listen((event) {
      _latestGyroscope = event;
    });
    _accelerometerSubscription = userAccelerometerEventStream().listen(
      _onAccelerometer,
    );
  }

  void _onAccelerometer(UserAccelerometerEvent event) {
    final gyro = _latestGyroscope;
    if (gyro == null) return;
    _samples.add(
      MotionSample(
        timestamp: DateTime.now().toUtc(),
        accelerometerX: event.x,
        accelerometerY: event.y,
        accelerometerZ: event.z,
        gyroscopeX: gyro.x,
        gyroscopeY: gyro.y,
        gyroscopeZ: gyro.z,
      ),
    );
    if (_samples.length < windowSize) return;
    onWindow(MotionWindow(samples: List.unmodifiable(_samples)));
    _samples.clear();
  }

  @override
  void stop() {
    _accelerometerSubscription?.cancel();
    _gyroscopeSubscription?.cancel();
    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;
    _latestGyroscope = null;
    _samples.clear();
  }

  @override
  void dispose() {
    stop();
  }
}
