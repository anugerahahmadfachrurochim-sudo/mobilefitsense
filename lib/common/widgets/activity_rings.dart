import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:mobile/utils/theme/app_theme.dart';

/// Shared concentric Google Fit / Apple Health style activity rings used on
/// Android, iOS, and Wear OS.
///
/// - Outer ring (lime): Active Minutes / Move
/// - Middle ring (orange): Calories burned
/// - Inner ring (cyan): Steps / Consistency
class ActivityRings extends StatelessWidget {
  const ActivityRings({
    super.key,
    required this.moveProgress,
    required this.caloriesProgress,
    required this.stepsProgress,
    this.size = 112,
    this.strokeWidth = 9,
    this.center,
  });

  final double moveProgress;
  final double caloriesProgress;
  final double stepsProgress;
  final double size;
  final double strokeWidth;
  final Widget? center;

  static const Color moveColor = FitSenseTheme.lime;
  static const Color caloriesColor = FitSenseTheme.orange;
  static const Color stepsColor = Color(0xFF38BDF8);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trackAlpha = isDark ? 0.18 : 0.22;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _ActivityRingsPainter(
              moveProgress: moveProgress.clamp(0.0, 1.0),
              caloriesProgress: caloriesProgress.clamp(0.0, 1.0),
              stepsProgress: stepsProgress.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              trackAlpha: trackAlpha,
            ),
          ),
          ?center,
        ],
      ),
    );
  }
}

class _ActivityRingsPainter extends CustomPainter {
  const _ActivityRingsPainter({
    required this.moveProgress,
    required this.caloriesProgress,
    required this.stepsProgress,
    required this.strokeWidth,
    required this.trackAlpha,
  });

  final double moveProgress;
  final double caloriesProgress;
  final double stepsProgress;
  final double strokeWidth;
  final double trackAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    const gap = 3.0;
    final outerRadius = (size.shortestSide - strokeWidth) / 2;
    final rings = <(double radius, double progress, Color color)>[
      (outerRadius, moveProgress, ActivityRings.moveColor),
      (
        outerRadius - strokeWidth - gap,
        caloriesProgress,
        ActivityRings.caloriesColor,
      ),
      (
        outerRadius - (strokeWidth + gap) * 2,
        stepsProgress,
        ActivityRings.stepsColor,
      ),
    ];

    for (final (radius, progress, color) in rings) {
      if (radius <= 4) continue;
      final rect = Rect.fromCircle(center: center, radius: radius);
      final trackPaint = Paint()
        ..color = color.withValues(alpha: trackAlpha)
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
  bool shouldRepaint(covariant _ActivityRingsPainter oldDelegate) =>
      oldDelegate.moveProgress != moveProgress ||
      oldDelegate.caloriesProgress != caloriesProgress ||
      oldDelegate.stepsProgress != stepsProgress ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.trackAlpha != trackAlpha;
}
