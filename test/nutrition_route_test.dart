import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/router/app_routes.dart';
import 'package:mobile/router/route_names.dart';

void main() {
  test('nutrition diary route is registered', () {
    expect(AppRoutes.find(RouteNames.nutrition), isNotNull);
  });
}
