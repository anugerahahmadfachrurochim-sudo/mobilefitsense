import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/health/screens/health_alerts_screen.dart';
import 'package:mobile/features/health/screens/health_summary_screen.dart';
import 'package:mobile/features/health/screens/heart_rate_screen.dart';
import 'package:mobile/features/health/screens/log_health_measurement_screen.dart';
import 'package:mobile/features/workout/screens/workout_screen.dart';

HealthSummaryModel _summary({bool withAlert = true}) {
  return HealthSummaryModel(
    date: DateTime(2026, 12, 11),
    restingHeartRate: 62,
    averageHeartRate: 78,
    minHeartRate: 48,
    maxHeartRate: 154,
    readingsCount: 42,
    source: 'manual',
    lastMeasuredAt: DateTime.now().subtract(const Duration(hours: 2)),
    alerts: withAlert
        ? [
            HealthAlertModel(
              id: '',
              category: 'heart_rate',
              severity: HealthAlertSeverity.high,
              title: 'Elevated resting heart rate',
              message: 'Recent readings are elevated.',
              recommendedAction: 'Rest and verify the sensor.',
              disclaimer: 'Not a diagnosis.',
              detectedAt: null,
            ),
          ]
        : const [],
  );
}

void main() {
  testWidgets('health summary shows heart-rate metrics and alert', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: HealthSummaryScreen(loader: () async => _summary())),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Ringkasan Kesehatan'), findsOneWidget);
    expect(find.textContaining('62'), findsWidgets);
    expect(find.textContaining('78'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Elevated resting heart rate'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Elevated resting heart rate'), findsOneWidget);
  });

  testWidgets('health summary shows empty alerts state', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HealthSummaryScreen(
          loader: () async => _summary(withAlert: false),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.scrollUntilVisible(
      find.text('Tidak ada peringatan aktif'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tidak ada peringatan aktif'), findsOneWidget);
  });

  testWidgets('heart rate screen shows resting heart rate detail', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: HeartRateScreen(summary: _summary())),
    );

    expect(find.text('Denyut nadi istirahat'), findsWidgets);
    expect(find.textContaining('62'), findsWidgets);
  });

  testWidgets('health alerts screen lists alerts', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HealthAlertsScreen(alerts: _summary().alerts)),
    );

    expect(find.text('Peringatan Kesehatan'), findsOneWidget);
    expect(find.text('Elevated resting heart rate'), findsOneWidget);
  });

  testWidgets('log measurement validates input before saving', (tester) async {
    var posterCalls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: LogHealthMeasurementScreen(
          poster:
              ({
                required measuredAt,
                heartRate,
                restingHeartRate,
                weightKg,
                sleepMinutes,
              }) async {
                posterCalls++;
                return const [];
              },
        ),
      ),
    );

    await tester.tap(find.text('Simpan pengukuran'));
    await tester.pump();

    expect(find.text('Field ini wajib diisi.'), findsOneWidget);
    expect(posterCalls, 0);
  });

  testWidgets('log measurement saves resting heart rate', (tester) async {
    int? savedResting;
    await tester.pumpWidget(
      MaterialApp(
        home: LogHealthMeasurementScreen(
          poster:
              ({
                required measuredAt,
                heartRate,
                restingHeartRate,
                weightKg,
                sleepMinutes,
              }) async {
                savedResting = restingHeartRate;
                return const [];
              },
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Denyut nadi istirahat'),
      '72',
    );
    await tester.tap(find.text('Simpan pengukuran'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(savedResting, 72);
    expect(find.text('Pengukuran tersimpan'), findsOneWidget);
  });

  testWidgets('workout screen renders without obsolete features', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WorkoutScreen()));

  });
}
