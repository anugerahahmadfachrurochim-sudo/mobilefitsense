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
        // Square Home cards read label first, then the value just below the
        // middle of the tile.
        padding: square
            ? const EdgeInsets.fromLTRB(12, 16, 12, 12)
            : const EdgeInsets.all(12),
        child: square
            ? Column(
                children: [
                  _labelText(context),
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
                  _labelText(context),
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
    final colors = Theme.of(context).colorScheme;
    final empty = value.trim().isEmpty || value.trim() == '--';
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: empty ? colors.onSurfaceVariant : null,
      ),
    );
  }

  Widget _labelText(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurface,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
    );
  }
}
