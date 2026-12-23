import 'package:material_ui/material_ui.dart';

class MetricStatCard extends StatelessWidget {
  const MetricStatCard({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.iconWidget,
    this.tint,
    this.accent,
    this.square = false,
  });

  final String value;
  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final Color? tint;
  final Color? accent;

  /// Renders the card at a 1:1 width-to-height ratio.
  final bool square;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = accent ?? colors.primary;
    final card = Card(
      margin: square ? EdgeInsets.zero : null,
      child: Padding(
        // Square Home cards sit slightly below center so the value reads
        // lower, while the label stays pinned to the bottom edge.
        padding: square
            ? const EdgeInsets.fromLTRB(12, 32, 12, 12)
            : const EdgeInsets.all(12),
        child: square
            ? Column(
                children: [
                  Expanded(
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _iconAvatar(context, iconColor),
                          const SizedBox(width: 8),
                          Flexible(child: _valueText(context)),
                        ],
                      ),
                    ),
                  ),
                  _labelText(colors),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _iconAvatar(context, iconColor),
                      const SizedBox(width: 8),
                      Flexible(child: _valueText(context)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _labelText(colors),
                ],
              ),
      ),
    );
    return square ? AspectRatio(aspectRatio: 1, child: card) : card;
  }

  Widget _iconAvatar(BuildContext context, Color iconColor) {
    final colors = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 18,
      backgroundColor: tint ?? colors.secondaryContainer,
      child:
          iconWidget ??
          Icon(icon ?? Icons.insights, size: 19, color: iconColor),
    );
  }

  Widget _valueText(BuildContext context) {
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.headlineSmall
          ?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  Widget _labelText(ColorScheme colors) {
    return Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: colors.onSurfaceVariant),
    );
  }
}
