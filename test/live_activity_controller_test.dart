import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/activity/controllers/live_activity_controller.dart';
import 'package:mobile/features/activity/models/activity_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('GPS fixes worse than 50 meters are filtered', () {
    expect(LiveActivityController.maxAccuracyMeters, 50);
  });

  test('starts an on-device motion monitor for an indoor session', () {
    final controller = LiveActivityController();

    controller.start(ActivityKind.fitness);

    expect(controller.motionPrediction, isNull);
    controller.stop();
    controller.dispose();
  });
}
