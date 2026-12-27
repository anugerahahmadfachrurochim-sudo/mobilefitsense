import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/router/app_routes.dart';
import 'package:mobile/router/route_names.dart';

void main() {
  test('registers separate authenticated routes for every goal flow', () {
    for (final name in [
      RouteNames.recommendedGoal,
      RouteNames.gainWeight,
      RouteNames.gainMuscle,
      RouteNames.loseWeight,
    ]) {
      final route = AppRoutes.find(name);
      expect(route, isNotNull);
      expect(route!.requiresAuth, isTrue);
    }
  });

  test('registers a separate authenticated tutorial route for every point', () {
    final steps = {
      'gain_weight': [
        'baseline',
        'nutrition',
        'strength',
        'recovery',
        'review',
      ],
      'gain_muscle': [
        'baseline',
        'technique',
        'progression',
        'protein',
        'recovery',
      ],
      'lose_weight': ['baseline', 'nutrition', 'cardio', 'strength', 'review'],
    };
    for (final entry in steps.entries) {
      for (final step in entry.value) {
        final route = AppRoutes.find(RouteNames.goalStep(entry.key, step));
        expect(route, isNotNull, reason: '${entry.key}/$step');
        expect(route!.requiresAuth, isTrue);
      }
    }
  });

  test(
    'registers the existing Gym and Fitness catalogs for goal navigation',
    () {
      expect(AppRoutes.find(RouteNames.gym), isNotNull);
      expect(AppRoutes.find(RouteNames.fitness), isNotNull);
      expect(AppRoutes.find(RouteNames.gym)!.requiresAuth, isTrue);
      expect(AppRoutes.find(RouteNames.fitness)!.requiresAuth, isTrue);
    },
  );
}
