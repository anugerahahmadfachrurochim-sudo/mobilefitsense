import 'dart:math' as math;

import '../models/activity_models.dart';
import '../models/motion_models.dart';

typedef MotionModelRunner = List<double> Function(List<double> features);

/// Runs a bundled TFLite motion model when available.
class OnDeviceActivityClassifier {
  const OnDeviceActivityClassifier({this.modelRunner});

  final MotionModelRunner? modelRunner;

  OnDeviceActivityPrediction classify(MotionWindow window) {
    if (window.samples.isEmpty) {
      return const OnDeviceActivityPrediction(
        kind: ActivityKind.other,
        confidence: 0,
        source: 'on_device',
        isUnknown: true,
      );
    }

    // A real on-device prediction requires the bundled TFLite artifact. Until
    // it is present, let the controller ask the ML API instead of presenting
    // the old threshold guess as a model prediction.
    if (modelRunner == null) {
      return const OnDeviceActivityPrediction(
        kind: ActivityKind.other,
        confidence: 0,
        source: 'backend_pending',
        isUnknown: true,
      );
    }

    final acceleration = window.samples
        .map(
          (sample) => math.sqrt(
            sample.accelerometerX * sample.accelerometerX +
                sample.accelerometerY * sample.accelerometerY +
                sample.accelerometerZ * sample.accelerometerZ,
          ),
        )
        .toList();
    final scores = modelRunner!(_modelFeatures(window, acceleration));
    if (scores.length != _modelLabels.length) {
      return const OnDeviceActivityPrediction(
        kind: ActivityKind.other,
        confidence: 0,
        source: 'backend_pending',
        isUnknown: true,
      );
    }
    var bestIndex = 0;
    for (var index = 1; index < scores.length; index++) {
      if (scores[index] > scores[bestIndex]) bestIndex = index;
    }
    final confidence = scores[bestIndex].clamp(0.0, 1.0).toDouble();
    return OnDeviceActivityPrediction(
      kind: _modelLabels[bestIndex],
      confidence: confidence,
      source: 'on_device',
      isUnknown: confidence < 0.5,
      modelVersion: 'motion-tflite-v1',
    );
  }

  static const _modelLabels = [
    ActivityKind.walking,
    ActivityKind.running,
    ActivityKind.cycling,
    ActivityKind.fitness,
    ActivityKind.other,
  ];

  List<double> _modelFeatures(MotionWindow window, List<double> acceleration) {
    final gyroMagnitude = window.samples
        .map(
          (sample) => math.sqrt(
            sample.gyroscopeX * sample.gyroscopeX +
                sample.gyroscopeY * sample.gyroscopeY +
                sample.gyroscopeZ * sample.gyroscopeZ,
          ),
        )
        .toList();
    return [
      _average(acceleration),
      _standardDeviation(acceleration),
      _average(gyroMagnitude),
      _standardDeviation(gyroMagnitude),
    ];
  }

  double _average(List<double> values) =>
      values.reduce((a, b) => a + b) / values.length;

  double _standardDeviation(List<double> values) {
    final average = _average(values);
    final variance =
        values
            .map((value) => math.pow(value - average, 2))
            .reduce((a, b) => a + b) /
        values.length;
    return math.sqrt(variance.toDouble());
  }
}
