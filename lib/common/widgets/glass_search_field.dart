import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Frosted-glass search field: blurred backdrop, translucent fill, thin light
/// border, and a clear button that appears while typing.
class GlassSearchField extends StatefulWidget {
  const GlassSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.radius = 20,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final double radius;

  @override
  State<GlassSearchField> createState() => _GlassSearchFieldState();
}

class _GlassSearchFieldState extends State<GlassSearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: (isDark ? const Color(0xFF121F35) : Colors.white).withValues(
              alpha: isDark ? 0.35 : 0.4,
            ),
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.15)
                  : const Color(0xFFE6E8EC),
            ),
          ),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: (value) {
              setState(() {});
              widget.onChanged(value);
            },
            decoration: InputDecoration(
              hintText: widget.hint,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                        widget.onChanged('');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
