import 'package:material_ui/material_ui.dart';

import 'package:mobile/localization/app_localizations.dart';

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
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9FBC4),
                    borderRadius: BorderRadius.circular(64),
                  ),
                  child: const Icon(
                    Icons.monitor_heart_outlined,
                    color: Color(0xFF0D1930),
                    size: 100,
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
                    backgroundColor: const Color(0xFF0D1930),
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
