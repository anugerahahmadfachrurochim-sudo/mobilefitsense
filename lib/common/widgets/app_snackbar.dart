import 'package:material_ui/material_ui.dart';

enum AppSnackBarType { success, error, info }

abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
  }) {
    final color = switch (type) {
      AppSnackBarType.success => Colors.green.shade700,
      AppSnackBarType.error => Theme.of(context).colorScheme.error,
      AppSnackBarType.info => Theme.of(context).colorScheme.inverseSurface,
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ),
    );
  }
}
