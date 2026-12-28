import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/router/app_router.dart';
import 'package:mobile/router/route_arguments.dart';
import 'package:mobile/router/route_names.dart';

class _FakeUser implements User {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  setUp(() {
    currentRouteUser = () => _FakeUser();
  });

  tearDown(() {
    currentRouteUser = () => null;
  });

  Route<dynamic>? generate(String? name, [RouteArguments? arguments]) {
    return AppRouter.onGenerateRoute(
      RouteSettings(name: name, arguments: arguments),
    );
  }

  test('opens authenticated routes with the current user attached', () {
    final route = generate(RouteNames.gainWeight);
    expect(route, isNotNull);
    expect(route!.settings.name, RouteNames.gainWeight);
    final arguments = route.settings.arguments;
    expect(arguments, isA<RouteArguments>());
    final args = arguments as RouteArguments;
    expect(args.user, isNotNull);
    expect(args.user, isA<User>());
  });

  test('redirects authenticated routes when no user is signed in', () {
    currentRouteUser = () => null;
    final route = generate(RouteNames.gainWeight);
    expect(route!.settings.name, RouteNames.onboarding);
  });

  test('keeps an explicitly provided user', () {
    const stepRoute = '/goals/gain_weight/baseline';
    final route = generate(
      stepRoute,
      RouteArguments(goal: 'gain_weight', stepId: 'gain_weight-baseline'),
    );
    expect(route!.settings.name, stepRoute);
    final args = route.settings.arguments as RouteArguments;
    expect(args.user, isNotNull);
    expect(args.goal, 'gain_weight');
    expect(args.stepId, 'gain_weight-baseline');
  });

  test('does not inject a user for routes without auth requirement', () {
    final route = generate(RouteNames.notifications, const RouteArguments());
    final args = route!.settings.arguments as RouteArguments;
    expect(args.user, isNull);
  });
}
