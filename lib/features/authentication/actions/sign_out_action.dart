import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../common/widgets/app_sheets.dart';
import '../../../localization/app_localizations.dart';
import '../screens/onboarding_screen.dart';
import 'auth_event_action.dart';

/// Confirms, clears this user's local data, signs out, and returns to auth.
Future<void> confirmSignOut(BuildContext context, AppLocalizations l10n) async {
  final confirmed = await showAppConfirmSheet(
    context: context,
    title: l10n.signOut,
    message: l10n.confirmSignOut,
    confirmLabel: l10n.signOut,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (confirmed != true || !context.mounted) return;

  final bindings = AppBindingsScope.maybeOf(context);
  final navigator = Navigator.of(context);
  if (bindings != null) {
    try {
      // Announce while the Firebase token is still valid.
      final user = FirebaseAuth.instance.currentUser;
      await announceSignOut(
        context,
        email: user?.email,
        displayName: user?.displayName,
      );
    } catch (_) {
      // A notification failure must not block signing out.
    }
    // Clear this user's cache and queued writes before Firebase forgets the
    // UID, otherwise another account could read stale local data.
    try {
      await bindings.clearLocalData();
    } catch (_) {
      // Local cleanup must not block signing out.
    }
    try {
      await bindings.wearSyncRepository.publishUnlink();
    } catch (_) {
      // Unlinking the watch companion must not block signing out.
    }
    try {
      await bindings.authService.signOut();
    } catch (_) {
      // Navigation below still returns the user to the auth screen.
    }
  }
  navigator.pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
    (route) => false,
  );
}
