import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/features/progress/screens/progress_screen.dart';
import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/insights/screens/insights_screen.dart';
import 'package:mobile/features/workout/screens/workout_detail_screen.dart';
import 'package:mobile/features/activity/screens/log_activity_screen.dart';
import 'package:mobile/features/workout/screens/workout_screen.dart';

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

  testWidgets('workout screen shows the next session and exercises', (
    tester,
  ) async {
    await tester.pumpWidget(app(const WorkoutScreen()));

    expect(find.text('Latihan berikutnya'), findsOneWidget);
    expect(find.text('Full Body Strength'), findsOneWidget);
    expect(find.text('Bodyweight Squat'), findsOneWidget);
  });

  testWidgets('progress screen shows weekly progress summary', (tester) async {
    await tester.pumpWidget(app(const ProgressScreen()));

    expect(find.text('Ringkasan progres'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Minggu ini'),
      280,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Minggu ini'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Konsistensi'),
      300,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Konsistensi'), findsOneWidget);
  });

  testWidgets('activity screen shows activity and heart-rate cards', (
    tester,
  ) async {
    await tester.pumpWidget(app(const ActivityScreen()));

    expect(find.text('Aktivitas'), findsOneWidget);
    expect(find.text('Jalan kaki'), findsOneWidget);
    expect(find.text('Denyut jantung'), findsOneWidget);
  });

  testWidgets('insights screen shows evidence-based insight cards', (
    tester,
  ) async {
    await tester.pumpWidget(app(const InsightsScreen()));

    expect(find.text('Insight personal'), findsOneWidget);
    expect(find.text('Recovery check-in'), findsOneWidget);
    expect(find.text('Lihat detail'), findsNWidgets(2));
  });

  testWidgets('workout detail screen shows exercise checklist', (tester) async {
    await tester.pumpWidget(app(const WorkoutDetailScreen()));

    expect(find.text('Full Body Strength'), findsOneWidget);
    expect(find.text('Bodyweight Squat'), findsOneWidget);
    expect(find.text('Tandai selesai'), findsOneWidget);
  });

  testWidgets('log activity screen shows activity form fields', (tester) async {
    await tester.pumpWidget(app(const LogActivityScreen()));

    expect(find.text('Catat aktivitas'), findsOneWidget);
    expect(find.text('Jenis aktivitas'), findsOneWidget);
    expect(find.text('Simpan aktivitas'), findsOneWidget);
  });
}
