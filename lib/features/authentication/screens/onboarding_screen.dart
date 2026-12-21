import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/data/models/settings_content.dart';
import 'package:mobile/data/repositories/profile_service.dart';
import 'package:mobile/data/repositories/settings_content_repository.dart';
import 'package:mobile/data/services/auth_service.dart';
import 'package:mobile/data/services/device_settings_service.dart';
import 'package:mobile/features/home/screens/home_screen.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/helpers/profile_route.dart';
import 'package:mobile/utils/theme/app_theme.dart';

import 'complete_profile_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    this.authService,
    this.profileService,
    this.legalContentRepository,
  });

  final AuthService? authService;
  final ProfileService? profileService;
  final SettingsContentRepository? legalContentRepository;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _isLoading = false;
  String? _legalLocale;
  String? _errorMessage;
  Map<String, SettingsContentItem> _legalContent = const {};
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = _showTerms;
    _privacyRecognizer = TapGestureRecognizer()..onTap = _showPrivacyPolicy;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = AppLocalizations.of(context).locale.languageCode;
    if (_legalLocale == locale) return;
    _legalLocale = locale;
    final repository =
        widget.legalContentRepository ??
        AppBindingsScope.maybeOf(context)?.settingsContentRepository;
    if (repository != null) {
      _loadLegalContent(repository, locale);
    }
  }

  /// Loads the Terms and Privacy Policy from the backend catalog. The local
  /// strings remain only as an offline fallback.
  Future<void> _loadLegalContent(
    SettingsContentRepository repository,
    String locale,
  ) async {
    try {
      final result = await repository.getPageCached(
        page: 'privacy',
        locale: locale,
      );
      if (!mounted) return;
      setState(() {
        _legalContent = {for (final item in result.data.items) item.key: item};
      });
    } catch (_) {
      // Offline or server error: keep the bundled fallback document.
    }
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  /// Opens Android's add-account screen filtered to Google, so a new account
  /// can be registered before signing in.
  Future<void> _openAccountSettings() async {
    final opened = await const DeviceSettingsService().addGoogleAccount();
    if (!mounted || opened) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.addGoogleAccountFailed)),
    );
  }

  /// Slide-up sheet with the Google account already available on the device.
  /// Returns true to use it, false to open Google's own account picker, and
  /// null when the user dismisses the sheet.
  Future<bool?> _chooseGoogleAccount(GoogleSignInAccount account) {
    final l10n = AppLocalizations.of(context);
    final photo = account.photoUrl;
    return showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.googleChooseAccount,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: CircleAvatar(
                  backgroundImage: photo == null ? null : NetworkImage(photo),
                  child: photo == null ? const Icon(Icons.person) : null,
                ),
                title: Text(account.displayName ?? account.email),
                subtitle: Text(account.email),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.googleContinue),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.googleUseAnother),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _continueWithGoogle() async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    final authService =
        widget.authService ?? bindings?.authService ?? AuthService();
    final profileService =
        widget.profileService ?? bindings?.profileService ?? ProfileService();

    // When Google already has an account on this device, show it in our own
    // slide-up sheet instead of jumping to Google's centered dialog.
    final silent = await authService.attemptSilentGoogleAccount();
    if (!mounted) return;
    GoogleSignInAccount? preselected = silent;
    if (silent != null) {
      final choice = await _chooseGoogleAccount(silent);
      if (choice == null || !mounted) return;
      preselected = choice ? silent : null;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final account = await authService.signInWithGoogleAccount(
        account: preselected,
      );
      final credential = account.credential;
      final user = credential.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'missing-user',
          message: l10n.googleAccountUnavailable,
        );
      }
      // Best effort: keep Firebase's own user record in sync with Google so
      // the profile and bottom navigation have a photo even before the
      // backend profile is saved.
      try {
        if (account.displayName != null && account.displayName!.isNotEmpty) {
          await user.updateDisplayName(account.displayName);
        }
        if (account.photoUrl != null && account.photoUrl!.isNotEmpty) {
          await user.updatePhotoURL(account.photoUrl);
        }
      } catch (_) {
        // The account chooser fields are passed to the next screen anyway.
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
                  accountEmail: account.email,
                  accountDisplayName: account.displayName,
                  accountPhotoUrl: account.photoUrl,
                  accountGender: account.gender,
                  accountBirthDate: account.birthDate,
                )
              : HomeScreen(user: user),
        ),
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      debugPrint('Google sign-in failed: ${error.code}');
      if (!mounted) return;
      setState(() {
        // Firebase messages are English-only; the UI stays in ID or EN.
        _errorMessage = l10n.loginFailed;
      });
    } catch (error) {
      debugPrint('Google sign-in failed: ${error.runtimeType}: $error');
      if (!mounted) return;
      setState(() {
        _errorMessage = l10n.loginFailed;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showTerms() {
    final l10n = AppLocalizations.of(context);
    _showDocument(
      _legalContent['privacy.terms'],
      l10n.settingsTerms,
      l10n.settingsTermsBody,
    );
  }

  void _showPrivacyPolicy() {
    final l10n = AppLocalizations.of(context);
    _showDocument(
      _legalContent['privacy.policy'],
      l10n.settingsPrivacyPolicy,
      l10n.settingsPrivacyBody,
    );
  }

  void _showDocument(
    SettingsContentItem? item,
    String fallbackTitle,
    String fallbackBody,
  ) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(item?.title ?? fallbackTitle),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item?.subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    item!.subtitle!,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              Text(item?.body ?? fallbackBody),
              for (final (index, point)
                  in (item?.points ?? const []).indexed) ...[
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${index + 1}.',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (point.title.isNotEmpty)
                            Text(
                              point.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (point.body.isNotEmpty) Text(point.body),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  List<InlineSpan> _legalSpans(AppLocalizations l10n) {
    const linkColor = Colors.white;
    final linkStyle = const TextStyle(
      color: linkColor,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: linkColor,
    );
    return [
      TextSpan(text: l10n.onboardingLegalPrefix),
      TextSpan(
        text: l10n.settingsTerms,
        style: linkStyle,
        recognizer: _termsRecognizer,
      ),
      TextSpan(text: l10n.onboardingLegalConjunction),
      TextSpan(
        text: l10n.settingsPrivacyPolicy,
        style: linkStyle,
        recognizer: _privacyRecognizer,
      ),
      TextSpan(text: l10n.onboardingLegalSuffix),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/photos/onboarding_bg.jpg',
            fit: BoxFit.cover,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(color: Color(0x400D1930)),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xB30D1930),
                  Color(0x000D1930),
                  Color(0x330D1930),
                  Color(0xF20D1930),
                ],
                stops: [0, 0.3, 0.55, 1],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 700;
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox.shrink(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: compact ? 24 : 48),
                              Text(
                                l10n.onboardingTitle,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 32 : 38,
                                  height: 1.05,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.onboardingSubtitle,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: compact ? 14 : 16,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: compact ? 20 : 32),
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
                                    style: TextStyle(
                                      color: Colors.red.shade800,
                                    ),
                                  ),
                                ),
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: FilledButton.icon(
                                  onPressed: _isLoading
                                      ? null
                                      : _continueWithGoogle,
                                  icon: _isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Image.asset(
                                          'assets/icons/images/google/google.png',
                                          width: 22,
                                          height: 22,
                                        ),
                                  label: Text(
                                    _isLoading
                                        ? l10n.connecting
                                        : l10n.continueWithGoogle,
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: FitSenseTheme.orange,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _isLoading
                                    ? null
                                    : _openAccountSettings,
                                icon: const Icon(
                                  Icons.person_add_alt_1_outlined,
                                  size: 18,
                                ),
                                label: Text(l10n.addGoogleAccount),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Center(
                                child: Text.rich(
                                  TextSpan(
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                    children: _legalSpans(l10n),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
