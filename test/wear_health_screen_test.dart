import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/data/services/auth_service.dart';
import 'package:mobile/data/services/platform_health_service.dart';
import 'package:mobile/data/services/wear_device_service.dart';
import 'package:mobile/features/wear/screens/wear_health_screen.dart';
import 'package:mobile/features/wear/services/wear_local_store.dart';
import 'package:mobile/features/wear/wear_mode_scope.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/http/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends Fake implements AuthService {}

class _FakeHealthService extends PlatformHealthService {
  _FakeHealthService({
    required this.available,
    this.snapshot = const PlatformHealthSnapshot(),
  });

  final bool available;
  final PlatformHealthSnapshot snapshot;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> hasReadAccess() async => true;

  @override
  Future<bool> requestAccess() async => true;

  @override
  Future<PlatformHealthSnapshot> readToday({DateTime? now}) async => snapshot;
}

class _FakeWearDeviceService extends WearDeviceService {
  _FakeWearDeviceService({
    this.info = const WearDeviceInfo(isWatch: true, isRound: true),
    Stream<WearHeartRateReading>? hrStream,
  }) : _hrStream = hrStream ?? const Stream.empty();

  final WearDeviceInfo info;
  final Stream<WearHeartRateReading> _hrStream;

  @override
  Future<WearDeviceInfo> getDeviceInfo() async => info;

  @override
  Future<bool> checkHeartRatePermission() async => true;

  @override
  Future<bool> requestHeartRatePermission() async => true;

  @override
  Stream<WearHeartRateReading> heartRateStream() => _hrStream;
}

Widget _wrap({
  required Widget child,
  AppBindings? bindings,
  WearDeviceService? deviceService,
  Locale locale = const Locale('en'),
}) {
  const info = WearDeviceInfo(isWatch: true, isRound: true);
  final app = WearModeScope(
    info: info,
    deviceService: deviceService ?? _FakeWearDeviceService(info: info),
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
  if (bindings == null) return app;
  return AppBindingsScope(bindings: bindings, child: app);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('fitsense/wear'),
          (call) async => null,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('fitsense/wear'), null);
  });

  testWidgets(
    'shows linked FitSense backend weight/BMI/HR even when Health Connect is unavailable',
    (tester) async {
      tester.view.physicalSize = const Size(260, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final store = WearLocalStore();
      await store.saveLinkedAccount(
        const LinkedWearAccount(
          deviceId: 'wear_test',
          deviceToken: 'fs_wear_test_token_1234567890',
          uid: 'uid-1',
          displayName: 'Test User',
        ),
      );

      final client = ApiClient(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          if (request.url.path == '/api/home') {
            return http.Response(
              jsonEncode({
                'date': '2026-12-30T01:00:00+07:00',
                'activeMinutes': 18,
                'caloriesBurned': 140,
                'completedWorkouts': 1,
                'activeDays': 1,
                'averageHeartRate': 76,
                'consistencyPercent': 50,
                'weightKg': 50.0,
                'heightCm': 169.0,
                'insights': [],
              }),
              200,
            );
          }
          if (request.url.path == '/api/health/summary') {
            return http.Response(
              jsonEncode({
                'date': '2026-12-30T01:00:00+07:00',
                'restingHeartRate': 62,
                'averageHeartRate': 76,
                'readingsCount': 2,
                'source': 'wearable',
                'alerts': [],
              }),
              200,
            );
          }
          if (request.url.path == '/api/health/measurements') {
            return http.Response(jsonEncode({'items': []}), 200);
          }
          if (request.url.path == '/api/body-profile') {
            return http.Response('{}', 404);
          }
          return http.Response('{}', 404);
        }),
      );
      final bindings = AppBindings(
        apiClient: client,
        authService: _FakeAuthService(),
      );

      await tester.pumpWidget(
        _wrap(
          bindings: bindings,
          child: WearHealthScreen(
            healthService: _FakeHealthService(available: false),
            localStore: store,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Health Connect is unavailable on this watch.'),
        findsNothing,
      );
      expect(find.textContaining('FitSense'), findsOneWidget);
      expect(find.textContaining('76 bpm'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('62 bpm'), 100);
      expect(find.text('62 bpm'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('18 min'), 100);
      expect(find.text('18 min'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('50.0 kg'), 100);
      expect(find.text('50.0 kg'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('17.5'), 100);
      expect(find.text('17.5'), findsOneWidget);
    },
  );

  testWidgets('reads live watch HR sensor and uploads snapshot to FitSense', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(260, 420);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = WearLocalStore();
    await store.saveLinkedAccount(
      const LinkedWearAccount(
        deviceId: 'wear_test',
        deviceToken: 'fs_wear_test_token_1234567890',
        uid: 'uid-1',
        displayName: 'Test User',
      ),
    );

    Map<String, dynamic>? postedBody;
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        if (request.method == 'POST' &&
            request.url.path == '/api/health/measurements') {
          postedBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({'alerts': []}), 200);
        }
        if (request.url.path == '/api/health/measurements') {
          return http.Response(jsonEncode({'items': []}), 200);
        }
        return http.Response('{}', 404);
      }),
    );
    final bindings = AppBindings(
      apiClient: client,
      authService: _FakeAuthService(),
    );

    final hrController = StreamController<WearHeartRateReading>();
    addTearDown(hrController.close);
    final deviceService = _FakeWearDeviceService(
      info: const WearDeviceInfo(
        isWatch: true,
        isRound: true,
        hasHeartRateSensor: true,
      ),
      hrStream: hrController.stream,
    );

    await tester.pumpWidget(
      _wrap(
        bindings: bindings,
        deviceService: deviceService,
        child: WearHealthScreen(
          healthService: _FakeHealthService(available: false),
          deviceService: deviceService,
          localStore: store,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    hrController.add(
      WearHeartRateReading(
        bpm: 84,
        accuracy: 3,
        timestamp: DateTime.utc(2026, 12, 30),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.textContaining('84 bpm'), findsOneWidget);
    expect(find.textContaining('Sensor'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Send to FitSense'), 100);
    await tester.tap(find.text('Send to FitSense'));
    await tester.pumpAndSettle();

    expect(postedBody?['heartRate'], 84);
    expect(postedBody?['source'], 'wearable');
    expect(find.text('Measurement saved.'), findsOneWidget);
  });

  testWidgets('merges Health Connect snapshot when available', (tester) async {
    tester.view.physicalSize = const Size(260, 460);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrap(
        child: WearHealthScreen(
          healthService: _FakeHealthService(
            available: true,
            snapshot: const PlatformHealthSnapshot(
              steps: 4321,
              calories: 250,
              distanceMeters: 3100,
              heartRate: 71,
              sleepMinutes: 425,
              oxygenSaturation: 98,
              weightKg: 60.5,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4321'), findsOneWidget);
    expect(find.textContaining('71 bpm'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('7h 5m'), 100);
    expect(find.text('7h 5m'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('3.10 km'), 100);
    expect(find.text('3.10 km'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('98%'), 100);
    expect(find.text('98%'), findsOneWidget);
  });

  testWidgets('shows helpful empty state without Health Connect error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(260, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrap(
        child: WearHealthScreen(
          healthService: _FakeHealthService(available: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Health Connect is unavailable on this watch.'),
      findsNothing,
    );
    expect(find.text('No health data recorded today.'), findsOneWidget);
    expect(find.text('Measure BPM'), findsOneWidget);
  });
}
