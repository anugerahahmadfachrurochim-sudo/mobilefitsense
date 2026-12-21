import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

import 'models/activity_models.dart';

/// Localized label for one activity kind.
///
/// Shared by the list, detail, and logging screens so no screen shows the raw
/// enum name, which is always English.
String activityKindLabel(ActivityKind kind, AppLocalizations l10n) =>
    switch (kind) {
      ActivityKind.walking => l10n.walking,
      ActivityKind.outdoorWalking => l10n.outdoorWalking,
      ActivityKind.jogging => l10n.jogging,
      ActivityKind.running => l10n.running,
      ActivityKind.outdoorRunning => l10n.outdoorRunning,
      ActivityKind.nordicWalking => l10n.nordicWalking,
      ActivityKind.hiking => l10n.hiking,
      ActivityKind.cycling => l10n.cycling,
      ActivityKind.roadCycling => l10n.roadCycling,
      ActivityKind.mountainBiking => l10n.mountainBiking,
      ActivityKind.indoorWalking => l10n.indoorWalking,
      ActivityKind.indoorRunning => l10n.indoorRunning,
      ActivityKind.elliptical => l10n.elliptical,
      ActivityKind.stairStepper => l10n.stairStepper,
      ActivityKind.fitness => l10n.fitness,
      ActivityKind.gym => l10n.gym,
      ActivityKind.homeWorkout || ActivityKind.workout => l10n.homeWorkout,
      ActivityKind.swimming => l10n.activity,
      ActivityKind.strength => l10n.strength,
      ActivityKind.yoga => l10n.activity,
      ActivityKind.other => l10n.activity,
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
  ActivityKind.walking ||
  ActivityKind.outdoorWalking ||
  ActivityKind.indoorWalking => Icons.directions_walk,
  ActivityKind.nordicWalking => Icons.nordic_walking,
  ActivityKind.hiking => Icons.hiking,
  ActivityKind.jogging ||
  ActivityKind.running ||
  ActivityKind.outdoorRunning ||
  ActivityKind.indoorRunning => Icons.directions_run,
  ActivityKind.cycling => Icons.directions_bike,
  ActivityKind.roadCycling => Icons.pedal_bike,
  ActivityKind.mountainBiking => Icons.terrain,
  ActivityKind.elliptical => Icons.loop,
  ActivityKind.stairStepper => Icons.stairs_outlined,
  ActivityKind.fitness ||
  ActivityKind.gym ||
  ActivityKind.strength => Icons.fitness_center,
  ActivityKind.homeWorkout || ActivityKind.workout => Icons.sports_gymnastics,
  ActivityKind.swimming => Icons.pool,
  ActivityKind.yoga => Icons.self_improvement,
  ActivityKind.other => Icons.bolt_outlined,
};
