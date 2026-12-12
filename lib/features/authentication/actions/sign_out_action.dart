import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../localization/app_localizations.dart';
import '../screens/auth_gateway_screen.dart';

/// Confirms, clears this user's local data, signs out, and returns to auth.
Future<void> confirmSignOut(BuildContext context, AppLocalizations l10n) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.signOut),
      content: Text(l10n.confirmSignOut),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.signOut),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final bindings = AppBindingsScope.maybeOf(context);
  final navigator = Navigator.of(context);
  if (bindings != null) {
    // Clear this user's cache and queued writes before Firebase forgets the
    // UID, otherwise another account could read stale local data.
    try {
      await bindings.clearLocalData();
    } catch (_) {
      // Local cleanup must not block signing out.
    }
    try {
      await bindings.authService.signOut();
    } catch (_) {
      // Navigation below still returns the user to the auth screen.
    }
  }
  navigator.pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const AuthGatewayScreen()),
    (route) => false,
  );
}
