import 'package:firebase_auth/firebase_auth.dart';

import '../../data/repositories/profile_service.dart';

/// Typed bag passed through [Navigator.pushNamed].
///
/// Every field is optional so a route can be opened from a notification or a
/// test without wiring the whole app. Screens that need a value guard against
/// null themselves.
class RouteArguments {
  const RouteArguments({
    this.user,
    this.profileService,
    this.accountEmail,
    this.accountDisplayName,
    this.accountPhotoUrl,
    this.accountGender,
    this.accountBirthDate,
  });

  final User? user;
  final ProfileService? profileService;
  final String? accountEmail;
  final String? accountDisplayName;
  final String? accountPhotoUrl;
  final String? accountGender;
  final DateTime? accountBirthDate;
}
