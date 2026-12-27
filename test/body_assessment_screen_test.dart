import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/body_assessment/screens/body_assessment_screen.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';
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
          loader: () async => const BodyProfile(
            heightCm: 170,
            weightKg: 90,
            bmi: 31.14,
            waistCm: 100,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mengurangi berat badan'), findsOneWidget);
    expect(find.text('Hubungkan sensor atau wearable'), findsOneWidget);
    expect(find.text('Buka rencana yang direkomendasikan'), findsOneWidget);
  });
}
