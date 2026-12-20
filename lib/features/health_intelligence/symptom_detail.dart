import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/localization/app_localizations.dart';

import 'models/health_intelligence_models.dart';

/// Full details of one saved symptom report.
EntityDetailScreen symptomDetail(
  SymptomCheckResult result,
  AppLocalizations l10n,
) {
  return EntityDetailScreen(
    title: l10n.historyTabSymptoms,
    sections: [
      DetailSection(
        title: l10n.symptomChecker,
        text: '${result.urgencyLabel}\n${result.disclaimer}',
      ),
      if (result.conditions.isNotEmpty)
        DetailSection(
          title: l10n.historyConditions,
          items: [
            for (final condition in result.conditions)
              DetailItem(
                label: condition.name,
                value: '${condition.matchPercent}%',
              ),
          ],
        ),
      if (result.redFlags.isNotEmpty)
        DetailSection(
          title: l10n.historyRedFlags,
          accent: true,
          text: result.redFlags.map((flag) => '• $flag').join('\n'),
        ),
      if (result.recommendations.isNotEmpty)
        DetailSection(
          title: l10n.historyRecommendations,
          text: result.recommendations.map((item) => '• $item').join('\n'),
        ),
    ],
  );
}
