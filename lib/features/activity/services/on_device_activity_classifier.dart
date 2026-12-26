import 'dart:math' as math;

import '../models/activity_models.dart';
import '../models/motion_models.dart';

typedef MotionModelRunner = List<double> Function(List<double> features);

/// Local motion baseline. It is intentionally deterministic and can later be
/// replaced by the TFLite adapter without changing the session contract.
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

    final acceleration = window.samples
        .map(
          (sample) => math.sqrt(
            sample.accelerometerX * sample.accelerometerX +
                sample.accelerometerY * sample.accelerometerY +
                sample.accelerometerZ * sample.accelerometerZ,
          ),
        )
        .toList();
    if (modelRunner != null) {
      final scores = modelRunner!(_modelFeatures(window, acceleration));
      if (scores.isNotEmpty) {
        var bestIndex = 0;
        for (var index = 1; index < scores.length; index++) {
          if (scores[index] > scores[bestIndex]) bestIndex = index;
        }
        final confidence = scores[bestIndex].clamp(0.0, 1.0).toDouble();
        return OnDeviceActivityPrediction(
          kind: _modelLabels[bestIndex.clamp(0, _modelLabels.length - 1)],
          confidence: confidence,
          source: 'on_device',
          isUnknown: confidence < 0.5,
          modelVersion: 'motion-tflite-v1',
        );
      }
    }
    final mean = acceleration.reduce((a, b) => a + b) / acceleration.length;
    final variance =
        acceleration
            .map((value) => math.pow(value - mean, 2).toDouble())
            .reduce((a, b) => a + b) /
        acceleration.length;
    final deviation = math.sqrt(variance);
    final confidence = (1 - deviation / 4).clamp(0.1, 0.95).toDouble();

    return OnDeviceActivityPrediction(
      kind: deviation < 1.5 ? ActivityKind.walking : ActivityKind.running,
      confidence: confidence,
      source: 'on_device',
      isUnknown: false,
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
