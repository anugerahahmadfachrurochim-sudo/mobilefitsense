import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/activity/models/motion_models.dart';
import 'package:mobile/features/activity/services/on_device_activity_classifier.dart';

void main() {
  test('requests backend ML when no on-device model is bundled', () {
    final classifier = OnDeviceActivityClassifier();
    final window = MotionWindow(
      samples: List.generate(
        20,
        (index) => MotionSample(
          timestamp: DateTime.utc(
            2026,
            1,
            1,
          ).add(Duration(milliseconds: index * 50)),
          accelerometerX: index.isEven ? 0.8 : 1.2,
          accelerometerY: 0.1,
          accelerometerZ: 9.8,
          gyroscopeX: 0.1,
          gyroscopeY: 0.1,
          gyroscopeZ: 0.1,
        ),
      ),
    );

    final prediction = classifier.classify(window);

    expect(prediction.kind, ActivityKind.other);
    expect(prediction.source, 'backend_pending');
    expect(prediction.isUnknown, isTrue);
    expect(prediction.confidence, 0);
  });

  test('returns unknown for an empty window', () {
    final prediction = OnDeviceActivityClassifier().classify(
      const MotionWindow(samples: []),
    );

    expect(prediction.kind, ActivityKind.other);
    expect(prediction.isUnknown, isTrue);
    expect(prediction.confidence, 0);
  });

  test('uses a local model runner when one is provided', () {
    final classifier = OnDeviceActivityClassifier(
      modelRunner: (_) => [0.05, 0.1, 0.8, 0.05, 0.0],
    );

    final prediction = classifier.classify(
      MotionWindow(
        samples: [
          MotionSample(
            timestamp: DateTime.utc(2026, 1, 1),
            accelerometerX: 1,
            accelerometerY: 1,
            accelerometerZ: 9,
            gyroscopeX: 0,
            gyroscopeY: 0,
            gyroscopeZ: 0,
          ),
        ],
      ),
    );

    expect(prediction.kind, ActivityKind.cycling);
    expect(prediction.confidence, 0.8);
    expect(prediction.modelVersion, 'motion-tflite-v1');
  });
}
