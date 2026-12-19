import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/features/progress/screens/progress_screen.dart';
import 'package:mobile/features/activity/screens/activity_screen.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/insights/screens/insights_screen.dart';
import 'package:mobile/features/workout/screens/workout_detail_screen.dart';
import 'package:mobile/features/workout/models/workout_models.dart';
import 'package:mobile/data/models/cached_result.dart';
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
    await tester.pumpWidget(
      app(
        ActivityScreen(
          loader: () async => ActivityOverview(
            totalMinutes: 24,
            calories: 164,
            activities: [
              ActivityRecord(
                id: 'walk-1',
                kind: ActivityKind.walking,
                title: 'Jalan kaki',
                startedAt: DateTime(2026, 12, 19, 8),
                durationMinutes: 24,
                calories: 164,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aktivitas'), findsOneWidget);
    expect(find.text('Jalan kaki'), findsOneWidget);
    expect(find.text('164 kcal'), findsWidgets);
    expect(find.text('24'), findsOneWidget);
  });

  testWidgets('activity screen offers the empty state when nothing is logged', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(ActivityScreen(loader: () async => const ActivityOverview())),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada aktivitas yang dicatat.'), findsOneWidget);
    expect(find.text('Tambah aktivitas'), findsWidgets);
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

  testWidgets('workout detail saves the session once every exercise is done', (
    tester,
  ) async {
    WorkoutSessionInput? captured;
    await tester.pumpWidget(
      app(
        WorkoutDetailScreen(
          saver: (input) async {
            captured = input;
            return const WriteResult.online();
          },
        ),
      ),
    );

    for (var index = 0; index < 3; index++) {
      await tester.tap(find.byType(CheckboxListTile).at(index));
      await tester.pump();
    }
    await tester.tap(find.text('Tandai selesai'));
    await tester.pumpAndSettle();

    expect(captured, isNotNull);
    expect(captured!.planId, isNotEmpty);
    expect(captured!.completedAt.isBefore(captured!.startedAt), isFalse);
    expect(captured!.notes, contains('Bodyweight Squat'));
  });

  testWidgets('log activity screen shows activity form fields', (tester) async {
    await tester.pumpWidget(app(const LogActivityScreen()));

    expect(find.text('Catat aktivitas'), findsOneWidget);
    expect(find.text('Jenis aktivitas'), findsOneWidget);
    expect(find.text('Simpan aktivitas'), findsOneWidget);
  });

  testWidgets('log activity screen saves the entered activity', (tester) async {
    ActivityLogInput? captured;
    await tester.pumpWidget(
      app(LogActivityScreen(saver: (input) async => captured = input)),
    );

    await tester.enterText(find.byType(TextFormField).at(0), '30');
    await tester.enterText(find.byType(TextFormField).at(1), '180');
    await tester.tap(find.text('Simpan aktivitas'));
    await tester.pumpAndSettle();

    expect(captured, isNotNull);
    expect(captured!.durationMinutes, 30);
    expect(captured!.calories, 180);
    expect(captured!.kind, ActivityKind.walking);
  });

  testWidgets('log activity screen rejects an invalid duration', (
    tester,
  ) async {
    ActivityLogInput? captured;
    await tester.pumpWidget(
      app(LogActivityScreen(saver: (input) async => captured = input)),
    );

    await tester.tap(find.text('Simpan aktivitas'));
    await tester.pumpAndSettle();

    expect(captured, isNull);
    expect(find.text('Durasi harus 1–1440 menit.'), findsOneWidget);
  });
}
