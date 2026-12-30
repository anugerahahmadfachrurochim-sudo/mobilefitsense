import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Frosted-glass search field: compact height, blurred backdrop, translucent
/// fill, thin light border, and a clear button that appears while typing.
class GlassSearchField extends StatefulWidget {
  const GlassSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.radius = 14,
    this.height = 40,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final double radius;
  final double height;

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
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: widget.height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: (isDark ? const Color(0xFF121212) : Colors.white).withValues(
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
            style: const TextStyle(fontSize: 13),
            onChanged: (value) {
              setState(() {});
              widget.onChanged(value);
            },
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(fontSize: 13),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              prefixIcon: const Icon(Icons.search, size: 18),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 36,
                minHeight: 36,
              ),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                        widget.onChanged('');
                      },
                      icon: const Icon(Icons.close),
                    ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 34,
                minHeight: 34,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
