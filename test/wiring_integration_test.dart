import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/data/repositories/personalization_repository.dart';
import 'package:mobile/data/services/saved_accounts_service.dart';
import 'package:mobile/features/body_assessment/controllers/body_assessment_controller.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/health/screens/health_alerts_screen.dart';
import 'package:mobile/features/health/screens/health_summary_screen.dart';
import 'package:mobile/features/personalization/models/profile_models.dart';
import 'package:mobile/features/personalization/screens/field_profile/profile_field_screen.dart';
import 'package:mobile/features/personalization/screens/settings/account_settings_screen.dart';
import 'package:mobile/utils/http/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('BodyAssessmentController resolves effective data and recommendation', () async {
    final controller = BodyAssessmentController(
      localeProvider: () => const Locale('en'),
    );
    final data = await controller.loadAssessment(
      profileOverride: const BodyProfile(
        heightCm: 170,
        weightKg: 90,
        gender: 'male',
      ),
      useCanonicalProfile: false,
    );
    expect(data.effective.hasEssentials, isTrue);
    expect(data.recommendation.hasGoal, isTrue);
    expect(data.recommendation.goal, 'lose_weight');
    controller.dispose();
  });

  testWidgets('ProfileFieldScreen persists edited field via repository', (
    tester,
  ) async {
    Map<String, dynamic>? savedPayload;
    final repository = PersonalizationRepository(
      apiClient: ApiClient(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          if (request.method == 'PUT' && request.url.path == '/api/users/me') {
            savedPayload = jsonDecode(request.body) as Map<String, dynamic>;
            return http.Response(jsonEncode(savedPayload), 200);
          }
          return http.Response(
            jsonEncode({'firstName': 'Ayu', 'username': 'ayu.updated'}),
            200,
          );
        }),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileFieldScreen(
          fieldKey: 'username',
          profile: const ProfileDraft(firstName: 'Ayu', username: 'ayu.old'),
          repository: repository,
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), 'ayu.updated');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(savedPayload?['username'], 'ayu.updated');
    expect(savedPayload?['firstName'], 'Ayu');
  });

  testWidgets('HealthSummaryScreen opens HealthAlertsScreen from section header', (
    tester,
  ) async {
    final summary = HealthSummaryModel(
      date: DateTime(2026, 12, 29),
      restingHeartRate: 62,
      averageHeartRate: 74,
      minHeartRate: 52,
      maxHeartRate: 140,
      readingsCount: 10,
      source: 'manual',
      lastMeasuredAt: DateTime.now(),
      alerts: [
        HealthAlertModel(
          id: 'a1',
          category: 'heart_rate',
          severity: HealthAlertSeverity.high,
          title: 'High pulse',
          message: 'Check recovery.',
          recommendedAction: 'Rest',
          disclaimer: 'Not a diagnosis.',
          detectedAt: null,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(home: HealthSummaryScreen(loader: () async => summary)),
    );
    await tester.pumpAndSettle();

    final button = find.widgetWithText(TextButton, 'Lihat semua');
    await tester.scrollUntilVisible(
      button,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.byType(HealthAlertsScreen), findsOneWidget);
    expect(find.text('High pulse'), findsOneWidget);
  });

  testWidgets('AccountSettingsScreen lists and removes saved accounts', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await SavedAccountsService().add(
      const SavedAccount(
        uid: 'u-saved-1',
        email: 'saved@example.com',
        displayName: 'Saved User',
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: AccountSettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Saved User'), findsOneWidget);
    expect(find.text('saved@example.com'), findsOneWidget);

    await tester.ensureVisible(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('Saved User'), findsNothing);
    expect(await SavedAccountsService().load(), isEmpty);
  });
}
