import 'package:material_ui/material_ui.dart';

import 'route_arguments.dart';

typedef RouteWidgetBuilder = Widget Function(
  BuildContext context,
  RouteArguments arguments,
);

/// One named route plus its authentication requirement.
class RouteDefinition {
  const RouteDefinition({
    required this.name,
    required this.builder,
    this.requiresAuth = false,
  });

  final String name;
  final RouteWidgetBuilder builder;
  final bool requiresAuth;
}
