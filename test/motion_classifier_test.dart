import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/activity/models/motion_models.dart';
import 'package:mobile/features/activity/services/on_device_activity_classifier.dart';

void main() {
  test('classifies a low-variance low-magnitude window as walking', () {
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

    expect(prediction.kind, ActivityKind.walking);
    expect(prediction.source, 'on_device');
    expect(prediction.confidence, greaterThan(0));
  });

  test('returns unknown for an empty window', () {
    final prediction = OnDeviceActivityClassifier().classify(
      const MotionWindow(samples: []),
    );

    expect(prediction.kind, ActivityKind.other);
    expect(prediction.isUnknown, isTrue);
    expect(prediction.confidence, 0);
  });
}
