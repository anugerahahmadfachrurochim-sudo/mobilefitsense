import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../models/google_account.dart';
import '../models/google_profile.dart';
import 'google_profile_parser.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    GoogleProfileParser? profileParser,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _profileParser = profileParser ?? const GoogleProfileParser();

  static const _peopleScopes = [
    'https://www.googleapis.com/auth/user.gender.read',
    'https://www.googleapis.com/auth/user.birthday.read',
  ];

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final GoogleProfileParser _profileParser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<GoogleAccount> signInWithGoogleAccount({bool useBrowser = false}) async {
    if (useBrowser) {
      try {
        // Firebase's provider flow opens the OAuth page in a browser sheet,
        // which slides up on Android instead of the centered native picker.
        final credential = await _auth.signInWithProvider(GoogleAuthProvider());
        final user = credential.user;
        return GoogleAccount(
          credential: credential,
          email: user?.email,
          displayName: user?.displayName,
          photoUrl: user?.photoURL,
        );
      } catch (_) {
        // The OAuth client may not be configured for this platform; fall back
        // to the device account picker instead of failing sign-in.
      }
    }
    final googleUser = await _authenticate();
    final googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    final userCredential = await _auth.signInWithCredential(credential);
    final googleProfile = await _googleProfile(googleUser);
    return GoogleAccount(
      credential: userCredential,
      email: googleUser.email,
      displayName: googleUser.displayName,
      photoUrl: googleUser.photoUrl,
      gender: googleProfile?.gender,
      birthDate: googleProfile?.birthDate,
    );
  }

  Future<GoogleSignInAccount> _authenticate() async {
    try {
      return await _googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );
    } on GoogleSignInException catch (error) {
      if (error.code != GoogleSignInExceptionCode.canceled) rethrow;
      // Play Services sometimes keeps a stale account session ("Account
      // reauth failed"). Revoke it and let the user pick the account again.
      try {
        await _googleSignIn.disconnect();
      } catch (_) {
        try {
          await _googleSignIn.signOut();
        } catch (_) {
          // Nothing cached to clear.
        }
      }
      return _googleSignIn.authenticate(scopeHint: const ['email', 'profile']);
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    return (await signInWithGoogleAccount()).credential;
  }

  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  /// Best effort: Google only exposes gender and birthday when the account has
  /// them and the user grants the extra People API scopes. Place of birth is
  /// not part of the Google profile at all.
  Future<GoogleProfile?> _googleProfile(GoogleSignInAccount googleUser) async {
    try {
      final client = googleUser.authorizationClient;
      final authorization = await client.authorizeScopes(_peopleScopes);
      final response = await http.get(
        Uri.parse(
          'https://people.googleapis.com/v1/people/me?personFields=genders,birthdays',
        ),
        headers: {'Authorization': 'Bearer ${authorization.accessToken}'},
      );
      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return _profileParser.parse(body);
    } catch (_) {
      return null;
    }
  }
}
