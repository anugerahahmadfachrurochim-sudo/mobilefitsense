import '../../../data/models/async_controller.dart';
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

  Future<void> signOut() async {
    await (_authService ?? AuthService()).signOut();
    reset();
  }

  static AsyncLoader<AuthSession> _googleSignIn(AuthService service) {
    return () async {
      final credential = await service.signInWithGoogle();
      final user = credential.user;
      if (user == null) {
        throw StateError('Authentication returned no user.');
      }
      return AuthSession(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoURL,
        isNewUser: credential.additionalUserInfo?.isNewUser ?? false,
      );
    };
  }
}
