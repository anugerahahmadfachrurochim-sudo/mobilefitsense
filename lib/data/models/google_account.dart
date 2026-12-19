import 'package:firebase_auth/firebase_auth.dart';

/// The Firebase credential plus the Google account fields that Firebase
/// sometimes omits from the signed-in user.
class GoogleAccount {
  const GoogleAccount({
    required this.credential,
    this.email,
    this.displayName,
    this.photoUrl,
    this.gender,
    this.birthDate,
  });

  final UserCredential credential;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final String? gender;
  final DateTime? birthDate;
}
