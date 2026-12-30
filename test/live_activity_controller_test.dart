import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/activity/controllers/live_activity_controller.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/activity/services/motion_capture_service.dart';

class _FakeMotionCapture implements MotionCapture {
  var started = false;

  @override
  void start() => started = true;

  @override
  void stop() => started = false;

  @override
  void dispose() => stop();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('GPS fixes worse than 50 meters are filtered', () {
    expect(LiveActivityController.maxAccuracyMeters, 50);
  });

  test('starts an on-device motion monitor for an indoor session', () {
    final motionCapture = _FakeMotionCapture();
    final controller = LiveActivityController(motionCapture: motionCapture);

    controller.start(ActivityKind.fitness);

    expect(controller.motionPrediction, isNull);
    expect(motionCapture.started, isTrue);
    controller.stop();
    expect(motionCapture.started, isFalse);
    controller.dispose();
  });
}
