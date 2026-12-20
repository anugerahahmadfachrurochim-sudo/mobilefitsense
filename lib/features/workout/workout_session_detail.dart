import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/formatters/app_formatters.dart';

import 'models/workout_models.dart';

/// Full details of one completed workout session.
EntityDetailScreen workoutSessionDetail(
  WorkoutSessionModel session,
  AppLocalizations l10n,
) {
  return EntityDetailScreen(
    title: session.planTitle.isEmpty ? session.planId : session.planTitle,
    sections: [
      DetailSection(
        title: l10n.workoutsTitle,
        items: [
          DetailItem(
            label: l10n.workoutsTitle,
            value: session.planTitle,
            icon: Icons.fitness_center,
          ),
          DetailItem(
            label: l10n.historyStartedAt,
            value: AppFormatters.dateTime(session.startedAt),
            icon: Icons.play_circle_outline,
          ),
          DetailItem(
            label: l10n.historyFinishedAt,
            value: AppFormatters.dateTime(session.completedAt),
            icon: Icons.check_circle_outline,
          ),
          DetailItem(
            label: l10n.duration,
            value: '${session.durationMinutes} ${l10n.minutes}',
            icon: Icons.timer_outlined,
          ),
          DetailItem(
            label: l10n.caloriesBurned,
            value:
                '${session.caloriesBurned.toStringAsFixed(0)} ${l10n.kcalUnit}',
            icon: Icons.local_fire_department_outlined,
          ),
          if (session.notes != null && session.notes!.isNotEmpty)
            DetailItem(
              label: l10n.optionalNotes,
              value: session.notes!,
              icon: Icons.notes_outlined,
            ),
          DetailItem(
            label: l10n.activityRecordId,
            value: session.id,
            icon: Icons.fingerprint,
          ),
        ],
      ),
    ],
  );
}
