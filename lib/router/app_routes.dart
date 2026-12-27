import 'package:mobile/router/auth_routes.dart';
import 'package:mobile/router/fitness_routes.dart';
import 'package:mobile/router/goal_routes.dart';
import 'package:mobile/router/goal_step_routes.dart';
import 'package:mobile/router/health_routes.dart';
import 'package:mobile/router/main_routes.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/settings_routes.dart';

/// Every named route in the app.
class AppRoutes {
  const AppRoutes._();

  static final List<RouteDefinition> all = [
    ...authRoutes,
    ...mainRoutes,
    ...healthRoutes,
    ...fitnessRoutes,
    ...goalRoutes,
    ...goalStepRoutes,
    ...settingsRoutes,
  ];

  static RouteDefinition? find(String? name) {
    if (name == null) return null;
    for (final definition in all) {
      if (definition.name == name) return definition;
    }
    return null;
  }
}
