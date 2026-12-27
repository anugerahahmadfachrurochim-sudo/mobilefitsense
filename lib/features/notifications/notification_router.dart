import 'package:material_ui/material_ui.dart';

import '../../localization/app_localizations.dart';
import '../../router/app_router.dart';
import '../../router/route_names.dart';

/// Maps a backend notification route to a named route.
class NotificationRouter {
  const NotificationRouter._();

  static Future<void> open(BuildContext context, String route) async {
    final normalized = route.trim().toLowerCase();
    if (normalized == 'home' || normalized.isEmpty) {
      Navigator.of(context).popUntil((item) => item.isFirst);
      return;
    }

    final String? destination = switch (normalized) {
      'insights' => RouteNames.insights,
      'health' => RouteNames.healthSummary,
      'workout' => RouteNames.workout,
      'progress' => RouteNames.progress,
      'nutrition' => RouteNames.nutrition,
      'body_metrics' => RouteNames.bodyMetrics,
      'symptoms' => RouteNames.symptomChecker,
      'goals' => RouteNames.goals,
      'settings' => RouteNames.settings,
      _ => null,
    };

    if (destination == null) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.notificationsUnavailable)));
      return;
    }

    await AppRouter.open(context, destination);
  }
}
