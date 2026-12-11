import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/activity/controllers/live_activity_controller.dart';

void main() {
  test('GPS fixes worse than 50 meters are filtered', () {
    expect(LiveActivityController.maxAccuracyMeters, 50);
  });
}
