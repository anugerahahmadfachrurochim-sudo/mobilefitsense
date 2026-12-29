import 'package:material_ui/material_ui.dart';

import 'package:mobile/common/widgets/app_asset_image.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/constants/app_colors.dart';

import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _PulseLogo(),
            const SizedBox(height: 20),
            Text(
              l10n.appName,
              style: const TextStyle(
                color: AppColors.lime,
                fontSize: 34,
                fontWeight: FontWeight.w600,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tagline,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseLogo extends StatelessWidget {
  const _PulseLogo();

  @override
  Widget build(BuildContext context) {
    return const AppAssetImage(
      'assets/logo/logo-foreground.png',
      size: 112,
      fallbackIcon: Icons.fitness_center,
    );
  }
}
