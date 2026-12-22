import 'package:material_ui/material_ui.dart';

import 'glass_card.dart';

/// Frosted card that reacts to touch like a physical glass surface: it
/// scales down slightly and glows on press, with no ink splash or grey box.
///
/// A card without [onTap] is not interactive at all: it does not react to
/// touches, so only the parts that really do something respond.
class PressableGlass extends StatefulWidget {
  const PressableGlass({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.radius = 24,
    this.margin,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final EdgeInsetsGeometry? margin;

  @override
  State<PressableGlass> createState() => _PressableGlassState();
}

class _PressableGlassState extends State<PressableGlass> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final card = Material(
      type: MaterialType.transparency,
      child: GlassCard(
        padding: widget.padding,
        radius: widget.radius,
        margin: widget.margin,
        onTap: widget.onTap,
        child: widget.child,
      ),
    );
    if (widget.onTap == null) {
      return card;
    }
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            boxShadow: _pressed
                ? [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.4),
                      spreadRadius: 2,
                    ),
                  ]
                : const [],
          ),
          child: card,
        ),
      ),
    );
  }
}
