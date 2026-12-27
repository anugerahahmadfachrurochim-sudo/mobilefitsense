import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/common/widgets/app_expansion_tile.dart';
import 'package:mobile/common/widgets/entity_detail_screen.dart';
import 'package:mobile/features/goals/models/goal_models.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/history/screens/history_screen.dart';
import 'package:mobile/localization/app_localizations.dart';

void main() {
  Widget app(Widget child) {
    return MaterialApp(
      localizationsDelegates: [
        ...GlobalMaterialLocalizations.delegates,
        AppLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('id'),
      home: child,
    );
  }

  testWidgets('history hub exposes one tab per recorded domain', (
    tester,
  ) async {
    await tester.pumpWidget(app(const HistoryScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Aktivitas'), findsWidgets);
    expect(find.text('Kesehatan'), findsOneWidget);
    // A scrollable TabBar builds only the visible labels, so count the tabs
    // through the widget itself.
    expect(tester.widget<TabBar>(find.byType(TabBar)).tabs, hasLength(6));
    expect(find.text('Belum ada riwayat di bagian ini.'), findsOneWidget);
  });

  testWidgets('expansion inside one card draws no inner border lines', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Card(
            clipBehavior: Clip.antiAlias,
            child: AppExpansionTile(
              title: const Text('FAQ'),
              children: const [Text('Isi jawaban')],
            ),
          ),
        ),
      ),
    );

    final tile = tester.widget<ExpansionTile>(find.byType(ExpansionTile));
    final shape = tile.shape! as Border;
    expect(shape.top.style, BorderStyle.none);
    expect(shape.bottom.style, BorderStyle.none);
    expect(find.byType(Divider), findsNothing);
  });

  testWidgets('entity detail renders every section field', (tester) async {
    await tester.pumpWidget(
      app(
        const EntityDetailScreen(
          title: 'Detail',
          sections: [
            DetailSection(
              title: 'Ringkasan',
              items: [DetailItem(label: 'Nilai', value: '78')],
              text: 'Catatan',
            ),
          ],
        ),
      ),
    );

    expect(find.text('Detail'), findsOneWidget);
    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Nilai'), findsOneWidget);
    expect(find.text('78'), findsOneWidget);
    expect(find.text('Catatan'), findsOneWidget);
  });

  test('health measurement parses the backend record', () {
    final measurement = HealthMeasurementModel.fromJson({
      'id': 'm1',
      'metric': 'heart_rate',
      'value': 78,
      'unit': 'bpm',
      'source': 'manual',
      'recordedAt': '2026-12-20T08:15:00+07:00',
    });

    expect(measurement.metric, 'heart_rate');
    expect(measurement.value, 78);
    expect(measurement.unit, 'bpm');
    expect(measurement.recordedAt, isNotNull);
  });



  test('goal snapshot keeps its recorded timestamp', () {
    final goals = FitnessGoals.fromJson({
      'dailyCalorieTarget': 2100,
      'dailyActiveMinutes': 40,
      'dailyStepTarget': 9000,
      'weeklyWorkoutTarget': 4,
      'targetWeightKg': 55,
      'updatedAt': '2026-12-20T21:00:00+07:00',
    });

    expect(goals.dailyCalorieTarget, 2100);
    expect(goals.weeklyWorkoutTarget, 4);
    expect(goals.targetWeightKg, 55);
    expect(goals.updatedAt, isNotNull);
  });
}
