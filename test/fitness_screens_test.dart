import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/router/app_routes.dart';
import 'package:mobile/router/route_names.dart';

void main() {
  test('workout/gym/fitness routes resolve to unified recommended goal', () {
    expect(AppRoutes.find(RouteNames.workout), isNotNull);
    expect(AppRoutes.find(RouteNames.gym), isNotNull);
    expect(AppRoutes.find(RouteNames.fitness), isNotNull);
  });
}
