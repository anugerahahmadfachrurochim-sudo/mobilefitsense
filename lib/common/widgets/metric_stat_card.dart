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
        // Square Home cards sit slightly below center so the value and label
        // read lower inside the tile.
        padding: square
            ? const EdgeInsets.fromLTRB(12, 32, 12, 12)
            : const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: tint ?? colors.secondaryContainer,
                  child:
                      iconWidget ??
                      Icon(icon ?? Icons.insights, size: 19, color: iconColor),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
    return square ? AspectRatio(aspectRatio: 1, child: card) : card;
  }
}
