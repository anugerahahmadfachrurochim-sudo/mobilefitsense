import 'package:material_ui/material_ui.dart';

import '../../../localization/app_localizations.dart';

/// Bilingual, in-app steps for logging meals, portions, macros, and water.
class NutritionGuideCard extends StatelessWidget {
  const NutritionGuideCard({
    super.key,
    this.initiallyExpanded = false,
    this.watchGuide = false,
  });

  final bool initiallyExpanded;
  final bool watchGuide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ExpansionTile(
        key: PageStorageKey('nutrition-guide-${l10n.locale.languageCode}'),
        initiallyExpanded: initiallyExpanded,
        leading: Icon(Icons.menu_book_outlined, color: colors.primary),
        title: Text(
          watchGuide
              ? l10n.wellnessNutritionWatchTutorialTitle
              : l10n.wellnessNutritionTutorialTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          watchGuide
              ? l10n.wellnessNutritionWatchTutorialSubtitle
              : l10n.wellnessNutritionTutorialSubtitle,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          for (var step = 1; step <= 5; step++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                radius: 15,
                child: Text('$step', style: const TextStyle(fontSize: 13)),
              ),
              title: Text(
                watchGuide
                    ? l10n.wellnessNutritionWatchTutorialStepTitle(step)
                    : l10n.wellnessNutritionTutorialStepTitle(step),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                watchGuide
                    ? l10n.wellnessNutritionWatchTutorialStepBody(step)
                    : l10n.wellnessNutritionTutorialStepBody(step),
              ),
              dense: true,
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}
