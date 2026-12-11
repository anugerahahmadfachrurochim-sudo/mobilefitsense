import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/common/common.dart';
import 'package:mobile/data/data.dart';
import 'package:mobile/features/features.dart';
import 'package:mobile/utils/utils.dart';

/// Compile-time guard for the public barrels: importing all four together
/// proves there are no ambiguous names and that every layer is re-exported.
void main() {
  test('public barrels expose each layer without ambiguous names', () {
    expect(
      [ApiFailure, CacheService, HealthApi, HomeRepository, WriteResult],
      everyElement(isNotNull),
    );
    expect(
      [
        ActivityScreen,
        AuthGatewayScreen,
        BodyMetricsScreen,
        HealthController,
        HomeScreen,
        InsightPriority,
        InsightsScreen,
        NutritionScreen,
        ProfileScreen,
        ProgressScreen,
        StravaScreen,
        WorkoutScreen,
      ],
      everyElement(isNotNull),
    );
    expect(
      [ApiClient, AppLogger, AppSizes, AppValidators, LocalStorage],
      everyElement(isNotNull),
    );
    expect(InsightPriority.values, hasLength(3));
  });
}

