import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/common/widgets/fit_sense_section_header.dart';
import 'package:mobile/common/widgets/insight_card.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.personalInsights)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          Text(
            l10n.insightDisclaimer,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          FitSenseSectionHeader(
            title: l10n.thisWeek,
            subtitle: l10n.recentActivity,
          ),
          const SizedBox(height: 12),
          InsightCard(
            title: l10n.recoveryCheckIn,
            summary: l10n.keepGoing,
            evidence: 'Based on 4 active days and 7h average sleep.',
            actionLabel: l10n.viewDetail,
          ),
          const SizedBox(height: 12),
          InsightCard(
            title: l10n.consistency,
            summary: l10n.completeWorkout,
            evidence: '3 of 4 planned sessions completed.',
            actionLabel: l10n.viewDetail,
            priority: InsightPriority.low,
          ),
        ],
      ),
    );
  }
}
