import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/data/services/auth_service.dart';
import 'package:mobile/utils/helpers/profile_route.dart';
import 'package:mobile/data/repositories/profile_service.dart';

import 'complete_profile_screen.dart';

import 'package:mobile/features/home/screens/home_screen.dart';

class AuthGatewayScreen extends StatefulWidget {
  const AuthGatewayScreen({super.key, this.authService, this.profileService});

  final AuthService? authService;
  final ProfileService? profileService;

  @override
  State<AuthGatewayScreen> createState() => _AuthGatewayScreenState();
}

class _AuthGatewayScreenState extends State<AuthGatewayScreen> {
  AuthService? _authService;
  ProfileService? _profileService;
  bool _resolvedDependencies = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resolvedDependencies) return;
    _resolvedDependencies = true;
    final bindings = AppBindingsScope.maybeOf(context);
    _authService = widget.authService ?? bindings?.authService ?? AuthService();
    _profileService =
        widget.profileService ?? bindings?.profileService ?? ProfileService();
  }

  Future<void> _continueWithGoogle() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = _authService;
      final profileService = _profileService;
      if (authService == null || profileService == null) {
        throw StateError('Authentication services are not wired.');
      }
      final credential = await authService.signInWithGoogle();
      final user = credential.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'missing-user',
          message: l10n.googleAccountUnavailable,
        );
      }

      final hasProfile = await profileService.hasProfile(user.uid);
      if (!mounted) return;
      final destination = profileDestination(hasProfile: hasProfile);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => destination == ProfileDestination.profile
              ? CompleteProfileScreen(
                  user: user,
                  profileService: profileService,
                )
              : HomeScreen(user: user),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message ?? l10n.loginFailed;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = l10n.loginNetworkFailed;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                l10n.authTitle,
                style: TextStyle(
                  color: Color(0xFF0D1930),
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.authSubtitle,
                style: TextStyle(
                  color: Color(0xFF6B7890),
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade800),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: _isLoading ? null : _continueWithGoogle,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Image.asset(
                          'assets/icons/images/google/google.png',
                          width: 22,
                          height: 22,
                        ),
                  label: Text(
                    _isLoading ? l10n.connecting : l10n.continueWithGoogle,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0D1930),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  l10n.termsNotice,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF6B7890), fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
