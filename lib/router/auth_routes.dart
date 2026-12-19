import 'package:mobile/features/authentication/screens/complete_profile_screen.dart';
import 'package:mobile/features/authentication/screens/onboarding_screen.dart';
import 'package:mobile/features/authentication/screens/splash_screen.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

final List<RouteDefinition> authRoutes = [
  RouteDefinition(
    name: RouteNames.splash,
    builder: (context, arguments) => const SplashScreen(),
  ),
  RouteDefinition(
    name: RouteNames.onboarding,
    builder: (context, arguments) => const OnboardingScreen(),
  ),
  RouteDefinition(
    name: RouteNames.completeProfile,
    requiresAuth: true,
    builder: (context, arguments) {
      final user = arguments.user;
      final profileService = arguments.profileService;
      if (user == null || profileService == null) {
        return const OnboardingScreen();
      }
      return CompleteProfileScreen(
        user: user,
        profileService: profileService,
        accountEmail: arguments.accountEmail,
        accountDisplayName: arguments.accountDisplayName,
        accountPhotoUrl: arguments.accountPhotoUrl,
        accountGender: arguments.accountGender,
        accountBirthDate: arguments.accountBirthDate,
      );
    },
  ),
];
