import 'package:mobile/router/route_arguments.dart';
import 'package:mobile/router/route_definition.dart';
import 'package:mobile/router/route_names.dart';

/// Central place for redirect rules that would otherwise be duplicated in
/// every screen.
class RouteGuards {
  const RouteGuards._();

  /// Returns the route to redirect to, or null when the route may open.
  static String? redirect(
    RouteDefinition definition,
    RouteArguments arguments,
  ) {
    if (definition.requiresAuth && arguments.user == null) {
      return RouteNames.onboarding;
    }
    return null;
  }
}
