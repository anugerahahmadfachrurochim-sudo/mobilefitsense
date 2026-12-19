import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/authentication/screens/onboarding_screen.dart';
import 'package:mobile/router/app_routes.dart';
import 'package:mobile/router/route_arguments.dart';
import 'package:mobile/router/route_guards.dart';
import 'package:mobile/router/unknown_route.dart';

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

    final arguments = settings.arguments is RouteArguments
        ? settings.arguments! as RouteArguments
        : const RouteArguments();
    final redirect = RouteGuards.redirect(definition, arguments);
    if (redirect != null) {
      return MaterialPageRoute<void>(
        builder: (_) => const OnboardingScreen(),
        settings: RouteSettings(name: redirect),
      );
    }

    return MaterialPageRoute<void>(
      builder: (context) => definition.builder(context, arguments),
      settings: settings,
    );
  }

  static Future<void> open(
    BuildContext context,
    String name, {
    RouteArguments arguments = const RouteArguments(),
  }) {
    return Navigator.of(context).pushNamed(name, arguments: arguments);
  }
}
