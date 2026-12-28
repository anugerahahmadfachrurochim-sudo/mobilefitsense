import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../utils/theme/app_theme.dart';

/// Concentric Apple Watch / Google Fit style activity rings optimized for
/// round and square OLED Wear OS displays.
///
/// - Outer ring: Active Minutes (lime)
/// - Middle ring: Calories burned (orange)
/// - Inner ring: Steps (cyan)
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

  static const Color activeMinutesColor = FitSenseTheme.lime;
  static const Color caloriesColor = FitSenseTheme.orange;
  static const Color stepsColor = Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingsPainter(
              activeMinutesProgress: activeMinutesProgress.clamp(0.0, 1.0),
              caloriesProgress: caloriesProgress.clamp(0.0, 1.0),
              stepsProgress: stepsProgress.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
            ),
          ),
          if (center != null) center!,
        ],
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter({
    required this.activeMinutesProgress,
    required this.caloriesProgress,
    required this.stepsProgress,
    required this.strokeWidth,
  });

  final double activeMinutesProgress;
  final double caloriesProgress;
  final double stepsProgress;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final gap = 3.0;
    final outerRadius = (size.shortestSide - strokeWidth) / 2;
    final rings = <(double radius, double progress, Color color)>[
      (outerRadius, activeMinutesProgress, WearActivityRings.activeMinutesColor),
      (
        outerRadius - strokeWidth - gap,
        caloriesProgress,
        WearActivityRings.caloriesColor,
      ),
      (
        outerRadius - (strokeWidth + gap) * 2,
        stepsProgress,
        WearActivityRings.stepsColor,
      ),
    ];

    for (final (radius, progress, color) in rings) {
      if (radius <= 4) continue;
      final rect = Rect.fromCircle(center: center, radius: radius);
      final trackPaint = Paint()
        ..color = color.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawCircle(center, radius, trackPaint);

      if (progress <= 0) continue;
      final sweep = math.max(0.08, progress * math.pi * 2);
      final arcPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingsPainter oldDelegate) =>
      oldDelegate.activeMinutesProgress != activeMinutesProgress ||
      oldDelegate.caloriesProgress != caloriesProgress ||
      oldDelegate.stepsProgress != stepsProgress ||
      oldDelegate.strokeWidth != strokeWidth;
}
