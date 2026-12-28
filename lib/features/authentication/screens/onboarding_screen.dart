import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/common/widgets/app_sheets.dart';
import 'package:mobile/data/models/google_account.dart';
import 'package:mobile/data/models/settings_content.dart';
import 'package:mobile/data/repositories/profile_service.dart';
import 'package:mobile/data/repositories/settings_content_repository.dart';
import 'package:mobile/data/services/auth_service.dart';
import 'package:mobile/features/home/screens/home_screen.dart';
import 'package:mobile/features/wear/screens/wear_home_screen.dart';
import 'package:mobile/features/wear/services/wear_local_store.dart';
import 'package:mobile/features/wear/wear_mode_scope.dart';
import 'package:mobile/features/wear/wear_scaffold.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/helpers/profile_route.dart';
import 'package:mobile/utils/theme/app_theme.dart';

import '../actions/auth_event_action.dart';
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

  Future<void> _continueWithGoogle() async {
    final l10n = AppLocalizations.of(context);
    final bindings = AppBindingsScope.maybeOf(context);
    final authService =
        widget.authService ?? bindings?.authService ?? AuthService();
    final profileService =
        widget.profileService ?? bindings?.profileService ?? ProfileService();
    final isWatch = WearModeScope.isWatch(context);

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // One Google UI only: the full account picker, which also offers
      // "Add another account".
      final GoogleAccount account = await authService.signInWithGoogleAccount();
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

      if (!mounted) return;
      announceSignIn(
        context,
        email: account.email,
        displayName: account.displayName,
      );

      if (isWatch) {
        if (bindings != null) {
          try {
            await WearLocalStore().flushToBackend(
              activityRepository: bindings.activityRepository,
              healthApi: bindings.healthApi,
            );
          } catch (_) {
            // Optional best-effort flush immediately after watch sign-in.
          }
        }
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const WearHomeScreen()),
          (route) => false,
        );
        return;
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
    } on GoogleSignInException catch (error) {
      debugPrint('Google sign-in failed: ${error.code} - ${error.description}');
      if (!mounted) return;
      final unsupportedOnWatch =
          isWatch &&
          (error.code == GoogleSignInExceptionCode.unknownError ||
              error.code ==
                  GoogleSignInExceptionCode.providerConfigurationError ||
              error.code == GoogleSignInExceptionCode.uiUnavailable);
      final detail = (error.description ?? '').trim();
      setState(() {
        _errorMessage = unsupportedOnWatch
            ? l10n.wearSignInUnavailable
            : (detail.isEmpty
                  ? '${l10n.loginFailed} (${error.code.name})'
                  : '${l10n.loginFailed} (${error.code.name}: $detail)');
      });
    } on FirebaseAuthException catch (error) {
      debugPrint('Google sign-in failed: ${error.code}');
      if (!mounted) return;
      setState(() {
        // Firebase messages are English-only; the UI stays in ID or EN.
        _errorMessage = '${l10n.loginFailed} (${error.code})';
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
    showAppSheet<void>(
      context: context,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.35,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item?.title ?? fallbackTitle,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  if (item?.subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        item!.subtitle!,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  for (final paragraph
                      in (item?.body ?? fallbackBody)
                          .split('\n')
                          .map((value) => value.trim())
                          .where((value) => value.isNotEmpty))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        paragraph,
                        textAlign: TextAlign.justify,
                        style: const TextStyle(height: 1.5),
                      ),
                    ),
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
                              if (point.body.isNotEmpty)
                                Text(
                                  point.body,
                                  textAlign: TextAlign.justify,
                                  style: const TextStyle(height: 1.45),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<InlineSpan> _legalSpans(AppLocalizations l10n, bool isDark) {
    final linkColor = isDark ? Colors.white : const Color(0xFF0D1930);
    final linkStyle = TextStyle(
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
    if (WearModeScope.isWatch(context)) {
      return WearScaffold(
        title: l10n.wearSignIn,
        showBackButton: true,
        children: [
          Center(
            child: Image.asset(
              'assets/logo/logo-foreground.png',
              width: 30,
              height: 30,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.appName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: FitSenseTheme.lime,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            WearCard(
              borderColor: const Color(0xFFFF453A),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFF8A80),
                  fontSize: 10,
                  height: 1.3,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _isLoading ? null : _continueWithGoogle,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: FitSenseTheme.ink,
                      ),
                    )
                  : Image.asset(
                      'assets/icons/images/google/google.png',
                      width: 18,
                      height: 18,
                    ),
              label: Text(
                l10n.continueWithGoogle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: FitSenseTheme.orange,
                foregroundColor: FitSenseTheme.ink,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Instrument Sans',
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.wearSignedOutHint,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: FitSenseTheme.muted,
              fontSize: 9,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
        ],
      );
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/photos/onboarding_bg.jpg',
            fit: BoxFit.cover,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: isDark ? const Color(0x40000000) : const Color(0x33FFFFFF),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? const [
                        Color(0xB3000000),
                        Color(0x00000000),
                        Color(0x33000000),
                        Color(0xF2000000),
                      ]
                    : const [
                        Color(0xB3FFFFFF),
                        Color(0x00FFFFFF),
                        Color(0x33FFFFFF),
                        Color(0xF2FFFFFF),
                      ],
                stops: const [0, 0.3, 0.55, 1],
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
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF0D1930),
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
                                  color: isDark
                                      ? Colors.white70
                                      : const Color(0xFF44546A),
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
                                height: 45,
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
                                          width: 17,
                                          height: 17,
                                        ),
                                  label: Text(
                                    _isLoading
                                        ? l10n.connecting
                                        : l10n.continueWithGoogle,
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: FitSenseTheme.orange,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(48, 45),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 32,
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Center(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white70
                                          : const Color(0xFF44546A),
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                    children: _legalSpans(l10n, isDark),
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
