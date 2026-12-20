import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';

import 'models/goal_models.dart';

/// Full details of one saved goals snapshot.
EntityDetailScreen goalSnapshotDetail(
  FitnessGoals goals,
  AppLocalizations l10n,
) {
  return EntityDetailScreen(
    title: l10n.goalsAndTargets,
    sections: [
      DetailSection(
        title: l10n.goalsAndTargets,
        items: [
          DetailItem(
            label: l10n.dailyCalorieTarget,
            value: '${goals.dailyCalorieTarget}',
          ),
          DetailItem(
            label: l10n.dailyActiveMinutes,
            value: '${goals.dailyActiveMinutes}',
          ),
          DetailItem(
            label: l10n.dailyStepTarget,
            value: '${goals.dailyStepTarget}',
          ),
          DetailItem(
            label: l10n.weeklyWorkoutTarget,
            value: '${goals.weeklyWorkoutTarget}',
          ),
          if (goals.targetWeightKg != null)
            DetailItem(
              label: l10n.targetWeightLabel,
              value: '${goals.targetWeightKg!.toStringAsFixed(1)} kg',
            ),
          DetailItem(
            label: l10n.historyUpdatedAt,
            value: AppFormatters.dateTime(goals.updatedAt),
          ),
        ],
      ),
    ],
  );
}
