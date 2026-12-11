import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Frosted glass surface used across the app.
///
/// Blurs whatever sits behind it, then paints a translucent gradient, a thin
/// light border, and a soft shadow. Adapts to light and dark mode.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = 24,
    this.blur = 18,
    this.margin,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final double blur;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF121F35) : Colors.white;
    final topOpacity = isDark ? 0.55 : 0.62;
    final bottomOpacity = isDark ? 0.35 : 0.38;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.75);

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                base.withValues(alpha: topOpacity),
                base.withValues(alpha: bottomOpacity),
              ],
            ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: border, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.07),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    final wrapped = onTap == null
        ? content
        : InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: onTap,
            child: content,
          );
    return margin == null ? wrapped : Padding(padding: margin!, child: wrapped);
  }
}
