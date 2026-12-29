import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../data/models/async_controller.dart';
import '../../../data/models/google_account.dart';
import '../../../data/services/auth_service.dart';
import '../models/auth_models.dart';

class AuthenticationController extends AsyncController<AuthSession> {
  AuthenticationController({
    AuthService? authService,
    AsyncLoader<AuthSession>? signIn,
  }) : _authService = authService,
       super(signIn ?? _googleSignIn(authService ?? AuthService()));

  final AuthService? _authService;

  Future<void> signInWithGoogle() => load();

  /// Signs in with Google, records the resulting [AuthSession] in [state], and
  /// returns the full [GoogleAccount] (including optional People API profile
  /// hints). On non-watch devices, falls back to browser sign-in when Play
  /// Services reports an unavailable native UI.
  Future<GoogleAccount> signInWithGoogleAccount({
    bool allowBrowserFallback = true,
    void Function(GoogleSignInException error)? onBrowserFallback,
  }) async {
    final service = _authService ?? AuthService();
    GoogleAccount account;
    try {
      account = await service.signInWithGoogleAccount();
    } on GoogleSignInException catch (error) {
      final canFallbackToBrowser =
          allowBrowserFallback &&
          (error.code == GoogleSignInExceptionCode.unknownError ||
              error.code ==
                  GoogleSignInExceptionCode.providerConfigurationError ||
              error.code == GoogleSignInExceptionCode.uiUnavailable);
      if (!canFallbackToBrowser ||
          error.code == GoogleSignInExceptionCode.canceled) {
        rethrow;
      }
      onBrowserFallback?.call(error);
      account = await service.signInWithGoogleBrowser();
    }
    final user = account.credential.user;
    if (user != null) {
      await loadWith(
        () async => _sessionFromCredential(account.credential, user),
      );
    }
    return account;
  }

  Future<void> signOut() async {
    await (_authService ?? AuthService()).signOut();
    reset();
  }

  static AuthSession _sessionFromCredential(
    UserCredential credential,
    User user,
  ) {
    return AuthSession(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      isNewUser: credential.additionalUserInfo?.isNewUser ?? false,
    );
  }

  static AsyncLoader<AuthSession> _googleSignIn(AuthService service) {
    return () async {
      final credential = await service.signInWithGoogle();
      final user = credential.user;
      if (user == null) {
        throw StateError('Authentication returned no user.');
      }
      return _sessionFromCredential(credential, user);
    };
  }
}
