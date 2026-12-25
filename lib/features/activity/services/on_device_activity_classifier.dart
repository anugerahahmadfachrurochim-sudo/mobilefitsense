import 'dart:math' as math;

import '../models/activity_models.dart';
import '../models/motion_models.dart';

/// Local motion baseline. It is intentionally deterministic and can later be
/// replaced by the TFLite adapter without changing the session contract.
class OnDeviceActivityClassifier {
  const OnDeviceActivityClassifier();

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
}
