import 'package:material_ui/material_ui.dart';

import '../models/insight_priority.dart';

export '../models/insight_priority.dart';

class InsightCard extends StatelessWidget {
  const InsightCard({
    super.key,
    required this.title,
    required this.summary,
    this.evidence,
    this.actionLabel,
    this.onAction,
    this.onTap,
    this.priority = InsightPriority.normal,
  });

  final String title;
  final String summary;
  final String? evidence;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Opens the full detail view for this insight.
  final VoidCallback? onTap;

  final InsightPriority priority;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = switch (priority) {
      InsightPriority.low => colors.primary,
      InsightPriority.normal => colors.tertiary,
      InsightPriority.high => colors.error,
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, size: 20, color: accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 8),
              Text(summary, style: const TextStyle(height: 1.45)),
              if (evidence != null) ...[
                const SizedBox(height: 6),
                Text(
                  evidence!,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
              if (actionLabel != null) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 36),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
