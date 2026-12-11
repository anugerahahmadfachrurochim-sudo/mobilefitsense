import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/app_asset_image.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/theme/app_theme.dart';

import 'auth_gateway_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 210,
                  height: 210,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE3D6),
                    borderRadius: BorderRadius.circular(70),
                  ),
                  child: AppPhoto(
                    'assets/images/photos/home_hero.jpg',
                    width: 182,
                    height: 182,
                    radius: 56,
                    fallbackAsset: 'assets/images/people/onboarding_hero.png',
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Text(
                l10n.onboardingTitle,
                style: const TextStyle(
                  color: Color(0xFF0D1930),
                  fontSize: 38,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.onboardingSubtitle,
                style: const TextStyle(
                  color: Color(0xFF6B7890),
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AuthGatewayScreen(),
                      ),
                    );
                  },
                  icon: Image.asset(
                    'assets/icons/images/google/google.png',
                    width: 22,
                    height: 22,
                  ),
                  label: Text(l10n.continueWithGoogle),
                  style: FilledButton.styleFrom(
                    backgroundColor: FitSenseTheme.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  l10n.dataPrivate,
                  style: const TextStyle(
                    color: Color(0xFF6B7890),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
