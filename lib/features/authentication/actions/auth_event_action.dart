import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';

/// Announces a successful Google sign-in without blocking the auth flow.
void announceSignIn(
  BuildContext context, {
  String? email,
  String? displayName,
}) {
  final service = AppBindingsScope.maybeOf(context)?.authEventService;
  if (service == null) return;
  unawaited(service.signIn(email: email, displayName: displayName));
}

/// Announces a sign-out while the Firebase token is still available.
Future<void> announceSignOut(
  BuildContext context, {
  String? email,
  String? displayName,
}) async {
  final service = AppBindingsScope.maybeOf(context)?.authEventService;
  if (service == null) return;
  await service.signOut(email: email, displayName: displayName);
}
