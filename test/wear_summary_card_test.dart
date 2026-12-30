import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/common/widgets/wear_summary_card.dart';
import 'package:mobile/data/services/wear_device_service.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/health/screens/health_summary_screen.dart';
import 'package:mobile/features/health/services/watch_summary_loader.dart';
import 'package:mobile/features/home/models/home_model.dart';
import 'package:mobile/features/home/screens/home_screen.dart';
import 'package:mobile/features/wear/wear.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeUser extends Fake implements User {
  @override
  String? get displayName => 'Runner';

  @override
  String? get email => 'runner@example.com';

  @override
  String? get photoURL => null;
}

Widget _app(Widget child, {Locale locale = const Locale('id')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('WearSummaryCard displays honest dashes when watch has no data', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const WearSummaryCard(summary: WatchSummaryData())));
    await tester.pumpAndSettle();

    expect(find.textContaining('Wear OS'), findsOneWidget);
    expect(find.text('--'), findsWidgets);
    expect(find.textContaining('30'), findsNothing);
    expect(find.textContaining('500'), findsNothing);
    expect(find.textContaining('8000'), findsNothing);
  });

  testWidgets('WearSummaryCard renders all 8 smartwatch metrics', (
    tester,
  ) async {
    const data = WatchSummaryData(
      steps: 4520,
      heartRate: 68,
      sleepMinutes: 435,
      calories: 320,
      distanceMeters: 3450,
      oxygenSaturation: 98,
      activeMinutes: 42,
      weightKg: 66.5,
      fromWatch: true,
    );
    await tester.pumpWidget(_app(const WearSummaryCard(summary: data)));
    await tester.pumpAndSettle();

    expect(find.text('4,520'), findsWidgets);
    expect(find.text('68 bpm'), findsOneWidget);
    expect(find.text('7h 15m'), findsOneWidget);
    expect(find.text('320 kalori'), findsWidgets);
    expect(find.text('3.45 km'), findsOneWidget);
    expect(find.text('98%'), findsOneWidget);
    expect(find.text('42 min'), findsWidgets);
    expect(find.text('66.5 kg'), findsOneWidget);
  });

  testWidgets('WearHomeScreen hides 30m template target text', (tester) async {
    tester.view.physicalSize = const Size(240, 240);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const WearModeScope(
        info: WearDeviceInfo(isWatch: true, isRound: true),
        deviceService: WearDeviceService(),
        child: MaterialApp(
          locale: Locale('id'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: WearHomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('/30'), findsNothing);
    expect(find.textContaining('30 min'), findsNothing);
    expect(find.text('0/30 min'), findsNothing);
    expect(find.text('--'), findsWidgets);
  });

  testWidgets('HomeScreen opens with WearSummaryCard and no template banner', (
    tester,
  ) async {
    final home = HomeModel(
      date: DateTime(2026, 12, 30),
      activeMinutes: 38,
      caloriesBurned: 290,
      completedWorkouts: 1,
      activeDays: 2,
      averageHeartRate: 71,
      consistencyPercent: 55,
      insights: const [],
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeScreen(user: _FakeUser(), homeLoader: () async => home),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(WearSummaryCard), findsOneWidget);
    expect(find.textContaining('Langkah kecil'), findsNothing);
    expect(find.textContaining('Small steps'), findsNothing);
    final menuLabelTop = tester.getTopLeft(find.text('Penilaian Kesehatan')).dy;
    final wearCardTop = tester.getTopLeft(find.byType(WearSummaryCard)).dy;
    expect(menuLabelTop, lessThan(wearCardTop));
  });

  testWidgets('HealthSummaryScreen displays WearSummaryCard data', (
    tester,
  ) async {
    final summary = HealthSummaryModel(
      date: DateTime(2026, 12, 30),
      restingHeartRate: 60,
      averageHeartRate: 70,
      minHeartRate: 52,
      maxHeartRate: 132,
      readingsCount: 5,
      source: 'wearable',
      lastMeasuredAt: DateTime.now(),
      alerts: const [],
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: HealthSummaryScreen(
          loader: () async => summary,
          watchSummaryLoader: () async => const WatchSummaryData(
            steps: 6120,
            oxygenSaturation: 99,
            fromWatch: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WearSummaryCard), findsOneWidget);
    expect(find.text('6,120'), findsWidgets);
    expect(find.text('99%'), findsOneWidget);
  });
}
