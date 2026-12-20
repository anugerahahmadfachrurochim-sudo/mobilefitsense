import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

import 'models/activity_models.dart';

/// Localized label for one activity kind.
///
/// Shared by the list, detail, and logging screens so no screen shows the raw
/// enum name, which is always English.
String activityKindLabel(ActivityKind kind, AppLocalizations l10n) =>
    switch (kind) {
      ActivityKind.walking || ActivityKind.outdoorWalking => l10n.walking,
      ActivityKind.jogging => l10n.jogging,
      ActivityKind.running || ActivityKind.outdoorRunning => l10n.running,
      ActivityKind.cycling => l10n.cycling,
      ActivityKind.fitness => l10n.fitness,
      ActivityKind.gym => l10n.gym,
      ActivityKind.homeWorkout || ActivityKind.workout => l10n.homeWorkout,
      _ => l10n.activity,
    };

/// Localized label for a backend data source id.
String activitySourceLabel(String source, AppLocalizations l10n) =>
    switch (source) {
      'manual' => l10n.sourceManual,
      'sensor' => l10n.sourceSensor,
      'wearable' => l10n.sourceWearable,
      'gps' => l10n.sourceGps,
      'activity_sync' => l10n.sourceActivitySync,
      'integration' => l10n.sourceIntegration,
      'body_metrics' => l10n.sourceBodyMetrics,
      _ => source.isEmpty ? l10n.sourceActivity : source,
    };

/// Icon for one activity kind, shared by the same screens.
IconData activityKindIcon(ActivityKind kind) => switch (kind) {
  ActivityKind.walking || ActivityKind.outdoorWalking => Icons.directions_walk,
  ActivityKind.jogging ||
  ActivityKind.running ||
  ActivityKind.outdoorRunning => Icons.directions_run,
  ActivityKind.cycling => Icons.directions_bike,
  ActivityKind.fitness ||
  ActivityKind.gym ||
  ActivityKind.strength => Icons.fitness_center,
  ActivityKind.homeWorkout || ActivityKind.workout => Icons.sports_gymnastics,
  ActivityKind.swimming => Icons.pool,
  ActivityKind.yoga => Icons.self_improvement,
  ActivityKind.other => Icons.bolt_outlined,
};
