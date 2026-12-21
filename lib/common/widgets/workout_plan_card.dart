import 'package:material_ui/material_ui.dart';

class WorkoutPlanCard extends StatelessWidget {
  const WorkoutPlanCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.durationLabel,
    required this.exerciseLabel,
    required this.onPressed,
    this.progress,
    this.isFeatured = false,
    this.categoryLabel,
    this.focusLabel,
    this.caloriesLabel,
  });

  final String title;
  final String subtitle;
  final String durationLabel;
  final String exerciseLabel;
  final VoidCallback onPressed;
  final double? progress;
  final bool isFeatured;
  final String? categoryLabel;
  final String? focusLabel;
  final String? caloriesLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (isFeatured)
                    Icon(Icons.star_rounded, color: colors.tertiary),
                ],
              ),
              const SizedBox(height: 6),
              Text(subtitle, style: TextStyle(color: colors.onSurfaceVariant)),
              if (focusLabel != null && focusLabel!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  focusLabel!,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (categoryLabel != null)
                    _Pill(
                      icon: Icons.category_outlined,
                      text: categoryLabel!,
                    ),
                  _Pill(icon: Icons.schedule_outlined, text: durationLabel),
                  _Pill(
                    icon: Icons.fitness_center_outlined,
                    text: exerciseLabel,
                  ),
                  if (caloriesLabel != null)
                    _Pill(
                      icon: Icons.local_fire_department_outlined,
                      text: caloriesLabel!,
                    ),
                ],
              ),
              if (progress != null) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(value: progress),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: colors.onSurfaceVariant),
            const SizedBox(width: 5),
            Text(text, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
