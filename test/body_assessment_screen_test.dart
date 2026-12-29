import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/body_assessment/models/adaptive_goal_models.dart';
import 'package:mobile/features/body_assessment/screens/body_assessment_screen.dart';
import 'package:mobile/localization/app_localizations.dart';

void main() {
  testWidgets('shows an automatic goal and bilingual data actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          AppLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('id'),
        home: BodyAssessmentScreen(
          loader: () async => const AdaptiveGoalRecommendation(
            goal: 'lose_weight',
            confidence: 0.82,
            reasons: ['BMI tinggi'],
            sources: ['body_profile'],
            missingFields: [],
            measurements: {'Tinggi': '170 cm', 'Berat': '90 kg'},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mengurangi berat badan'), findsOneWidget);
    expect(find.text('Hubungkan sensor atau wearable'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Buka rencana yang direkomendasikan'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Buka rencana yang direkomendasikan'), findsOneWidget);
  });
}