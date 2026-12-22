import 'package:mobile/common/models/insight_priority.dart';
import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/localization/app_localizations.dart';

import 'models/insight_models.dart';

/// Full details of one personal insight.
EntityDetailScreen insightDetail(InsightItem item, AppLocalizations l10n) {
  return EntityDetailScreen(
    title: item.title,
    singleSurface: true,
    sections: [
      DetailSection(title: l10n.personalInsights, text: item.summary),
      if (item.evidence.isNotEmpty)
        DetailSection(
          title: l10n.insightEvidence,
          text: item.evidence.map((entry) => '• $entry').join('\n'),
        ),
      if (item.recommendedActions.isNotEmpty)
        DetailSection(
          title: l10n.insightRecommendedActions,
          text: item.recommendedActions.map((entry) => '• $entry').join('\n'),
        ),
      DetailSection(
        title: l10n.insightPriority,
        items: [
          DetailItem(
            label: l10n.insightPriority,
            value: switch (item.priority) {
              InsightPriority.high => l10n.riskHigh,
              InsightPriority.low => l10n.riskLow,
              InsightPriority.normal => l10n.riskModerate,
            },
          ),
        ],
      ),
      if (item.disclaimer.isNotEmpty)
        DetailSection(title: l10n.insightDisclaimer, text: item.disclaimer),
    ],
  );
}
