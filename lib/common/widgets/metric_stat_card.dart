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
  });

  final String value;
  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final Color? tint;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = accent ?? colors.primary;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: tint ?? colors.secondaryContainer,
              child:
                  iconWidget ??
                  Icon(icon ?? Icons.insights, size: 19, color: iconColor),
            ),
            const SizedBox(height: 15),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
