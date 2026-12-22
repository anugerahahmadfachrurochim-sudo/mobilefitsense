import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/data/models/intelligence_result.dart';
import 'package:mobile/features/health/screens/data_quality_screen.dart';
import 'package:mobile/features/health/screens/recording_hub_screen.dart';
import 'package:mobile/features/health_intelligence/models/health_intelligence_models.dart';
import 'package:mobile/localization/app_localizations.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    localizationsDelegates: [
      ...GlobalMaterialLocalizations.delegates,
      AppLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('id'),
    home: child,
  );

  testWidgets('data quality page shows the ML envelope and versions', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        DataQualityScreen(
          loader: () async => HealthScreeningResult(
            intelligence: IntelligenceResult.fromJson({
              'status': 'ok',
              'confidence': 0.6,
              'dataQuality': 'high',
              'modelVersion': 'fitsense-ml-v3',
              'ruleVersion': 'intelligence-service-v1',
              'result': <String, dynamic>{},
            }),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kualitas data'), findsOneWidget);
    expect(find.text('fitsense-ml-v3'), findsOneWidget);
    expect(find.text('intelligence-service-v1'), findsOneWidget);
  });

  testWidgets('recording hub lists every domain', (tester) async {
    await tester.pumpWidget(app(const RecordingHubScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Pencatatan'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(4));
  });
}
