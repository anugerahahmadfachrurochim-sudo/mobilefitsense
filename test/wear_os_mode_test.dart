import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/app.dart';
import 'package:mobile/common/widgets/glass_search_field.dart';
import 'package:mobile/data/services/wear_device_service.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/wear/wear.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWearDeviceService extends WearDeviceService {
  _FakeWearDeviceService({
    required this.info,
    this.hrGranted = true,
    Stream<WearHeartRateReading>? hrStream,
  }) : _hrStream = hrStream ?? const Stream.empty();

  final WearDeviceInfo info;
  final bool hrGranted;
  final Stream<WearHeartRateReading> _hrStream;

  @override
  Future<WearDeviceInfo> getDeviceInfo() async => info;

  @override
  Future<bool> checkHeartRatePermission() async => hrGranted;

  @override
  Future<bool> requestHeartRatePermission() async => hrGranted;

  @override
  Future<bool> checkActivityPermission() async => true;

  @override
  Future<bool> requestActivityPermission() async => true;

  @override
  Future<void> setKeepScreenOn(bool enabled) async {}

  @override
  Stream<WearHeartRateReading> heartRateStream() => _hrStream;
}

Widget _wrapWear(
  Widget child, {
  Locale locale = const Locale('id'),
  WearDeviceService? service,
  WearDeviceInfo info = const WearDeviceInfo(isWatch: true, isRound: true),
}) {
  return WearModeScope(
    info: info,
    deviceService: service ?? _FakeWearDeviceService(info: info),
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('wear device models parse platform maps safely', () {
    final info = WearDeviceInfo.fromMap({
      'isWatch': true,
      'isRound': true,
      'hasHeartRateSensor': true,
      'hasStepCounter': true,
      'sdkInt': 36,
    });
    expect(info.isWatch, isTrue);
    expect(info.isRound, isTrue);
    expect(info.hasHeartRateSensor, isTrue);
    expect(info.hasStepCounter, isTrue);
    expect(info.sdkInt, 36);

    final hr = WearHeartRateReading.fromMap({
      'bpm': 78.6,
      'accuracy': 3,
      'timestampMs': 1700000000000,
    });
    expect(hr.bpm, 79);
    expect(hr.accuracy, 3);

    final steps = WearStepReading.fromMap({
      'total': 500,
      'delta': 42,
      'timestampMs': 1700000000000,
    });
    expect(steps.total, 500);
    expect(steps.delta, 42);
  });

  test('heart rate zone thresholds match backend alerts', () {
    expect(wearHeartRateZone(35), WearHeartRateZone.low);
    expect(wearHeartRateZone(72), WearHeartRateZone.normal);
    expect(wearHeartRateZone(145), WearHeartRateZone.high);
    expect(wearHeartRateZone(185), WearHeartRateZone.emergency);

    expect(isValidWearBpm(0), isFalse);
    expect(isValidWearBpm(1), isTrue);
    expect(isValidWearBpm(300), isTrue);
    expect(isValidWearBpm(301), isFalse);
  });

  test('wear local store queues workouts and heart rate locally', () async {
    final store = WearLocalStore();
    await store.saveHeartRate(bpm: 74, measuredAt: DateTime.utc(2026, 12, 28));
    await store.saveWorkout(
      input: ActivityLogInput(
        kind: ActivityKind.running,
        title: 'Lari',
        startedAt: DateTime.utc(2026, 12, 28, 7),
        durationMinutes: 25,
        calories: 240,
        averageHeartRate: 148,
      ),
    );

    final summary = await store.loadSummary();
    expect(summary.pendingCount, 2);
    expect(summary.activeMinutes, 25);
    expect(summary.caloriesBurned, 240);
    expect(summary.lastHeartRate, 148);
  });

  testWidgets('FitSenseApp opens WearHomeScreen directly on Wear OS', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(227, 227);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const FitSenseApp(
        initialLocale: Locale('id'),
        wearDeviceInfo: WearDeviceInfo(
          isWatch: true,
          isRound: true,
          hasHeartRateSensor: true,
          hasStepCounter: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WearHomeScreen), findsOneWidget);
    expect(find.text('Hari ini'), findsOneWidget);
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Mulai Olahraga'),
      80,
      scrollable: scrollable,
    );
    expect(find.text('Mulai Olahraga'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Ukur BPM'),
      80,
      scrollable: scrollable,
    );
    expect(find.text('Ukur BPM'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Kesehatan Tubuh'),
      80,
      scrollable: scrollable,
    );
    expect(find.text('Kesehatan Tubuh'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Pengaturan'),
      80,
      scrollable: scrollable,
    );
    expect(find.text('Pengaturan'), findsOneWidget);
  });

  testWidgets('WearHeartRateScreen streams live BPM and disclaimer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(240, 240);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = StreamController<WearHeartRateReading>();
    addTearDown(controller.close);

    final service = _FakeWearDeviceService(
      info: const WearDeviceInfo(
        isWatch: true,
        isRound: true,
        hasHeartRateSensor: true,
      ),
      hrStream: controller.stream,
    );

    await tester.pumpWidget(
      _wrapWear(
        WearHeartRateScreen(deviceService: service),
        service: service,
        locale: const Locale('en'),
      ),
    );
    await tester.pump();

    controller.add(
      WearHeartRateReading(
        bpm: 82,
        accuracy: 3,
        timestamp: DateTime.utc(2026, 12, 28),
      ),
    );
    await tester.pump();

    expect(find.text('82'), findsOneWidget);
    expect(find.textContaining('Normal'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Not a medical diagnosis'),
      120,
    );
    expect(find.textContaining('Not a medical diagnosis'), findsOneWidget);
  });

  testWidgets('WearHeartRateScreen asks for permission when denied', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(240, 240);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final service = _FakeWearDeviceService(
      info: const WearDeviceInfo(
        isWatch: true,
        isRound: true,
        hasHeartRateSensor: true,
      ),
      hrGranted: false,
    );

    await tester.pumpWidget(
      _wrapWear(
        WearHeartRateScreen(deviceService: service),
        service: service,
        locale: const Locale('id'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Izin sensor detak jantung diperlukan.'), findsOneWidget);
    expect(find.text('Izinkan'), findsOneWidget);
  });

  testWidgets('WearWorkoutSummaryScreen blocks saving under 60 seconds', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(240, 240);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrapWear(
        WearWorkoutSummaryScreen(
          kind: ActivityKind.running,
          startedAt: DateTime.utc(2026, 12, 28, 7),
          elapsed: const Duration(seconds: 30),
          calories: 5,
        ),
        locale: const Locale('id'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Minimal 1 menit untuk disimpan.'), findsOneWidget);
    expect(find.text('Simpan'), findsNothing);
  });

  testWidgets('GlassSearchField uses compact 40px height', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GlassSearchField(hint: 'Search', onChanged: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final box = tester.getSize(find.byType(GlassSearchField));
    expect(box.height, 40);
  });

  testWidgets('WearSettingsScreen exposes full mobile-parity sections', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(240, 320);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrapWear(const WearSettingsScreen(), locale: const Locale('id')),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    for (final label in [
      'Notifikasi',
      'Akun & Profil',
      'Kesehatan & Data',
      'Tampilan OLED',
      'Privasi & Keamanan',
      'Bantuan & Tentang',
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        80,
        scrollable: scrollable,
      );
      expect(find.text(label), findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.text('Notifikasi'),
      -80,
      scrollable: scrollable,
    );
    await tester.tap(find.text('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Pengingat Olahraga'), findsOneWidget);
    expect(find.text('Jam Tenang'), findsOneWidget);
  });

  testWidgets('WearGoalsScreen, WearHistoryScreen, and WearInsightsScreen render', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(240, 320);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrapWear(const WearGoalsScreen(), locale: const Locale('id')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Target & Tujuan'), findsOneWidget);

    await tester.pumpWidget(
      _wrapWear(const WearHistoryScreen(), locale: const Locale('id')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Aktivitas'), findsOneWidget);

    await tester.pumpWidget(
      _wrapWear(const WearInsightsScreen(), locale: const Locale('id')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Insight & Peringatan'), findsWidgets);
    expect(find.text('Peringatan Kesehatan'), findsOneWidget);
  });
}
