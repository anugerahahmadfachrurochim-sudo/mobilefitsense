import 'activity_models.dart';

class MotionSample {
  const MotionSample({
    required this.timestamp,
    required this.accelerometerX,
    required this.accelerometerY,
    required this.accelerometerZ,
    required this.gyroscopeX,
    required this.gyroscopeY,
    required this.gyroscopeZ,
  });

  final DateTime timestamp;
  final double accelerometerX;
  final double accelerometerY;
  final double accelerometerZ;
  final double gyroscopeX;
  final double gyroscopeY;
  final double gyroscopeZ;
}

class MotionWindow {
  const MotionWindow({required this.samples});

  final List<MotionSample> samples;
}

class OnDeviceActivityPrediction {
  const OnDeviceActivityPrediction({
    required this.kind,
    required this.confidence,
    required this.source,
    required this.isUnknown,
    this.modelVersion = 'motion-baseline-v1',
  });

  final ActivityKind kind;
  final double confidence;
  final String source;
  final bool isUnknown;
  final String modelVersion;

  Map<String, dynamic> toJson() => {
    'activity': kind.apiValue,
    'confidence': confidence,
    'source': source,
    'isUnknown': isUnknown,
    'modelVersion': modelVersion,
  };
}
