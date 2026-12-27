import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/common/widgets/adaptive_goal_entry_card.dart';
import 'package:mobile/features/body_assessment/models/adaptive_goal_models.dart';
import 'package:mobile/features/body_metrics/models/body_metric_models.dart';
import 'package:mobile/localization/app_localizations.dart';

void main() {
  testWidgets('shows all 3 goals and all body measurements from ML recommendation', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: AdaptiveGoalEntryCard(
            loader: () async => const BodyProfile(heightCm: 170, weightKg: 65, waistCm: 80, gender: 'male'),
            metricLoader: () async => const BodyMetric(id: 'm1', weightKg: 65, bodyFatPercent: 18, muscleMassKg: 30, waistCm: 78),
            recommendationLoader: (profile, metric) async => const AdaptiveGoalRecommendation(
              goal: 'gain_muscle',
              confidence: 0.91,
              reasons: ['BMI normal'],
              sources: ['ml_service'],
              missingFields: [],
              engine: 'ml_hybrid_v1',
              measurements: {
                'Height': '170 cm',
                'Weight': '65 kg',
                'BMI': '22.5',
                'Waist': '78 cm',
                'Body fat': '18 %',
                'Muscle mass': '30 kg',
              },
              scores: {'gain_weight': 0.2, 'gain_muscle': 0.7, 'lose_weight': 0.1},
            ),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();

    expect(find.textContaining('ML/DL'), findsWidgets);
    // all 3 goal options visible
    expect(find.text('Gain weight'), findsOneWidget);
    expect(find.text('Gain muscle'), findsWidgets);
    expect(find.text('Lose weight'), findsOneWidget);
    // all body measurements shown
    expect(find.textContaining('170 cm'), findsOneWidget);
    expect(find.textContaining('65 kg'), findsOneWidget);
    expect(find.textContaining('78 cm'), findsOneWidget);
    expect(find.textContaining('18 %'), findsOneWidget);
    expect(find.textContaining('30 kg'), findsOneWidget);
  });
}
