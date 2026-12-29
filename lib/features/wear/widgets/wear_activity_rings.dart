import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/activity_rings.dart';

/// Wear OS wrapper around the shared [ActivityRings] widget so phone (Android
/// & iOS) and smartwatch share the exact same Google Fit / Apple Health rings.
class WearActivityRings extends StatelessWidget {
  const WearActivityRings({
    super.key,
    required this.activeMinutesProgress,
    required this.caloriesProgress,
    required this.stepsProgress,
    this.size = 116,
    this.strokeWidth = 9,
    this.center,
  });

  final double activeMinutesProgress;
  final double caloriesProgress;
  final double stepsProgress;
  final double size;
  final double strokeWidth;
  final Widget? center;

  static const Color activeMinutesColor = ActivityRings.moveColor;
  static const Color caloriesColor = ActivityRings.caloriesColor;
  static const Color stepsColor = ActivityRings.stepsColor;

  @override
  Widget build(BuildContext context) {
    return ActivityRings(
      moveProgress: activeMinutesProgress,
      caloriesProgress: caloriesProgress,
      stepsProgress: stepsProgress,
      size: size,
      strokeWidth: strokeWidth,
      center: center,
    );
  }
}
