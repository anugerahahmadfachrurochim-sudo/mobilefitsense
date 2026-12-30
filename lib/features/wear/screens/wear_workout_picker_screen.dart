import 'package:material_ui/material_ui.dart';

import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../../activity/activity_labels.dart';
import '../../activity/models/activity_models.dart';
import '../wear_scaffold.dart';
import 'wear_active_workout_screen.dart';

/// Compact Wear OS sport picker covering FitSense's primary workout types.
class WearWorkoutPickerScreen extends StatelessWidget {
  const WearWorkoutPickerScreen({super.key});

  static const _kinds = <ActivityKind>[
    ActivityKind.running,
    ActivityKind.walking,
    ActivityKind.jogging,
    ActivityKind.cycling,
    ActivityKind.gym,
    ActivityKind.fitness,
    ActivityKind.homeWorkout,
    ActivityKind.hiking,
    ActivityKind.indoorRunning,
    ActivityKind.indoorWalking,
    ActivityKind.strength,
    ActivityKind.yoga,
    ActivityKind.swimming,
    ActivityKind.other,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WearScaffold(
      title: l10n.wearChooseWorkout,
      showBackButton: true,
      children: [
        for (final kind in _kinds) ...[
          WearCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => WearActiveWorkoutScreen(kind: kind),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  activityKindIcon(kind),
                  color: FitSenseTheme.orange,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activityKindLabel(kind, l10n),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '~${LiveActivitySession(kind: kind, startedAt: DateTime.now()).caloriesPerMinute.round()} ${l10n.caloriesPerMinUnit}${kind.isOutdoor ? ' · ${l10n.wearOutdoorGps}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: FitSenseTheme.muted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}
