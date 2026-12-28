import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/authentication/screens/onboarding_screen.dart';
import 'package:mobile/features/home/screens/home_screen.dart';
import 'package:mobile/features/insights/screens/insights_screen.dart';
import 'package:mobile/features/notifications/screens/notifications_screen.dart';
import 'package:mobile/features/progress/screens/progress_screen.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

final List<RouteDefinition> mainRoutes = [
  RouteDefinition(
    name: RouteNames.home,
    requiresAuth: true,
    builder: (context, arguments) {
      final user = arguments.user;
      if (user == null) return const OnboardingScreen();
      return HomeScreen(user: user);
    },
  ),
  RouteDefinition(
    name: RouteNames.notifications,
    builder: (context, arguments) => const NotificationsScreen(),
  ),
  RouteDefinition(
    name: RouteNames.activity,
    requiresAuth: true,
    builder: (context, arguments) => const ActivityScreen(),
  ),
  RouteDefinition(
    name: RouteNames.progress,
    requiresAuth: true,
    builder: (context, arguments) => const ProgressScreen(),
  ),
  RouteDefinition(
    name: RouteNames.insights,
    requiresAuth: true,
    builder: (context, arguments) => const InsightsScreen(),
  ),
];
