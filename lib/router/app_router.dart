import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/authentication/screens/onboarding_screen.dart';
import 'package:mobile/router/app_routes.dart';
import 'package:mobile/router/route_arguments.dart';
import 'package:mobile/router/route_guards.dart';
import 'package:mobile/router/unknown_route.dart';

/// Resolves the current signed-in user for authenticated routes.
///
/// Top-level and overridable so tests can simulate a signed-in user
/// without initializing Firebase.
User? Function() currentRouteUser = _firebaseCurrentUser;

User? _firebaseCurrentUser() {
  try {
    return FirebaseAuth.instance.currentUser;
  } catch (_) {
    // Firebase is not initialized (unit tests).
    return null;
  }
}

/// Builds named routes for [MaterialApp.onGenerateRoute].
class AppRouter {
  const AppRouter._();

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final definition = AppRoutes.find(settings.name);
    if (definition == null) {
      return MaterialPageRoute<void>(
        builder: (_) => const UnknownRouteScreen(),
        settings: settings,
      );
    }

    final rawArguments = settings.arguments is RouteArguments
        ? settings.arguments! as RouteArguments
        : const RouteArguments();
    final arguments = _argumentsFor(settings.name, rawArguments);
    final redirect = RouteGuards.redirect(definition, arguments);
    if (redirect != null) {
      return MaterialPageRoute<void>(
        builder: (_) => const OnboardingScreen(),
        settings: RouteSettings(name: redirect),
      );
    }

    final routeSettings = arguments != rawArguments
        ? RouteSettings(name: settings.name, arguments: arguments)
        : settings;
    return MaterialPageRoute<void>(
      builder: (context) => definition.builder(context, arguments),
      settings: routeSettings,
    );
  }

  static Future<void> open(
    BuildContext context,
    String name, {
    RouteArguments arguments = const RouteArguments(),
  }) {
    final resolved = _argumentsFor(name, arguments);
    return Navigator.of(context).pushNamed(name, arguments: resolved);
  }

  /// Attaches the signed-in user to [arguments] when [name] maps to a
  /// route that requires authentication and the arguments do not
  /// already carry a user.
  static RouteArguments _argumentsFor(String? name, RouteArguments arguments) {
    if (arguments.user != null) return arguments;
    final definition = AppRoutes.find(name);
    if (definition == null || !definition.requiresAuth) return arguments;
    final user = currentRouteUser();
    if (user == null) return arguments;
    return arguments.withUser(user);
  }
}
