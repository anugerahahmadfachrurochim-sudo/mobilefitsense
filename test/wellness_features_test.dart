import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/bindings/app_bindings.dart';
import 'package:mobile/data/services/auth_service.dart';
import 'package:mobile/data/services/wear_device_service.dart';
import 'package:mobile/features/activity/models/activity_models.dart';
import 'package:mobile/features/activity/services/gpx_exporter.dart';
import 'package:mobile/features/mindfulness/models/mindfulness_models.dart';
import 'package:mobile/features/mindfulness/screens/calm_screen.dart';
import 'package:mobile/features/nutrition/models/nutrition_models.dart';
import 'package:mobile/features/nutrition/screens/nutrition_screen.dart';
import 'package:mobile/features/nutrition/widgets/nutrition_guide_card.dart';
import 'package:mobile/features/sleep/models/sleep_models.dart';
import 'package:mobile/features/sleep/screens/sleep_screen.dart';
import 'package:mobile/features/wear/screens/wear_calm_screen.dart';
import 'package:mobile/features/wear/screens/wear_nutrition_screen.dart';
import 'package:mobile/features/wear/screens/wear_sleep_screen.dart';
import 'package:mobile/features/wear/wear_mode_scope.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:mobile/utils/http/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthService extends Fake implements AuthService {}

Widget _wrap(Widget child, {AppBindings? bindings, bool isWatch = false}) {
  final app = MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
  final scoped = isWatch
      ? WearModeScope(
          info: const WearDeviceInfo(isWatch: true, isRound: true),
          deviceService: const WearDeviceService(),
          child: app,
        )
      : app;
  if (bindings == null) return scoped;
  return AppBindingsScope(bindings: bindings, child: scoped);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('buildActivityGpx produces valid Strava-compatible GPX 1.1 XML', () {
    final gpx = buildActivityGpx(
      ActivityRecord(
        id: 'act-1',
        kind: ActivityKind.running,
        title: 'Lari Pagi & Sprint <Cepat>',
        startedAt: DateTime.utc(2026, 12, 30, 6),
        durationMinutes: 30,
        calories: 310,
        source: 'wearable',
      ),
      routePoints: const [
        {'lat': -6.2, 'lng': 106.8, 'alt': 12.4},
      ],
    );
    expect(gpx, contains('<gpx version="1.1"'));
    expect(gpx, contains('Lari Pagi &amp; Sprint &lt;Cepat&gt;'));
    expect(gpx, contains('<trkpt lat="-6.2" lon="106.8">'));
    expect(gpx, contains('<ele>12.4</ele>'));
  });

  test('computeSleepQualityScore reflects duration and awakenings', () {
    expect(computeSleepQualityScore(480, 0), 100);
    expect(computeSleepQualityScore(300, 2), lessThan(60));
  });

  testWidgets(
    'nutrition tutorial renders five steps in Indonesian and English',
    (tester) async {
      for (final locale in const [Locale('id'), Locale('en')]) {
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ListView(
                children: const [NutritionGuideCard(initiallyExpanded: true)],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final l10n = AppLocalizations(locale);
        expect(find.text(l10n.wellnessNutritionTutorialTitle), findsOneWidget);
        expect(
          find.text(l10n.wellnessNutritionTutorialStepTitle(1)),
          findsOneWidget,
        );
        expect(
          find.text(l10n.wellnessNutritionTutorialStepTitle(5)),
          findsOneWidget,
        );
        expect(
          find.text(l10n.wellnessNutritionTutorialStepBody(5)),
          findsOneWidget,
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ListView(
                children: const [
                  NutritionGuideCard(watchGuide: true, initiallyExpanded: true),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(l10n.wellnessNutritionWatchTutorialTitle),
          findsOneWidget,
        );
        expect(
          find.text(l10n.wellnessNutritionWatchTutorialStepBody(5)),
          findsOneWidget,
        );
      }
    },
  );

  testWidgets('SleepScreen displays summary, history, and starts timer', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 12, 30, 6);
    await tester.pumpWidget(
      _wrap(
        SleepScreen(
          loader: () async => SleepSummary(
            sessionsCount: 1,
            averageDurationMinutes: 465,
            averageQualityScore: 94,
            consistencyScore: 100,
            latest: SleepSession(
              id: 's1',
              bedtime: now.subtract(const Duration(minutes: 465)),
              wakeTime: now,
              durationMinutes: 465,
              qualityScore: 94,
            ),
            sessions: [
              SleepSession(
                id: 's1',
                bedtime: now.subtract(const Duration(minutes: 465)),
                wakeTime: now,
                durationMinutes: 465,
                qualityScore: 94,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sleep Cycle'), findsOneWidget);
    expect(find.text('94/100'), findsOneWidget);
    expect(find.text('Mulai Tidur'), findsOneWidget);

    await tester.tap(find.text('Mulai Tidur'));
    await tester.pumpAndSettle();
    expect(find.text('Bangun & Simpan'), findsOneWidget);
  });

  testWidgets('CalmScreen toggles guided breathing session', (tester) async {
    await tester.pumpWidget(
      _wrap(
        CalmScreen(
          loader: () async => const MindfulnessSummary(
            sessionsCount: 2,
            todayMinutes: 5,
            totalMinutes: 12,
            streakDays: 3,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Calm & Napas'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
    expect(find.text('3 hari'), findsOneWidget);

    await tester.tap(find.text('Mulai Sesi'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Selesai & Simpan'), findsOneWidget);
    expect(find.text('Tarik napas'), findsOneWidget);
  });

  testWidgets('NutritionScreen loads real dataset foods and scales grams', (
    tester,
  ) async {
    Map<String, dynamic>? loggedBody;
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        if (request.url.path == '/api/nutrition/foods') {
          return http.Response(
            jsonEncode({
              'query': '',
              'source': 'food_catalog',
              'items': [
                {
                  'id': 'usda_173944',
                  'externalCode': '173944',
                  'name': 'Pisang',
                  'datasetSource': 'usda_fdc',
                  'defaultMealType': 'snack',
                  'caloriesPer100g': 89.0,
                  'proteinPer100g': 1.09,
                  'carbsPer100g': 22.8,
                  'fatPer100g': 0.33,
                  'defaultServingG': 100.0,
                  'servingLabel': '100 g',
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/nutrition/history') {
          return http.Response(jsonEncode({'items': []}), 200);
        }
        if (request.url.path == '/api/nutrition/water') {
          return http.Response(
            jsonEncode({'date': '2026-12-30', 'totalMl': 0, 'entries': []}),
            200,
          );
        }
        if (request.url.path == '/api/nutrition' && request.method == 'POST') {
          loggedBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'id': 'n1',
              'mealType': loggedBody!['mealType'],
              'name': loggedBody!['name'],
              'calories': loggedBody!['calories'],
              'source': loggedBody!['source'],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'date': '2026-12-30',
            'totals': {'calories': 0, 'proteinG': 0, 'carbsG': 0, 'fatG': 0},
            'entries': [],
          }),
          200,
        );
      }),
    );
    final bindings = AppBindings(
      apiClient: client,
      authService: _FakeAuthService(),
    );

    await tester.pumpWidget(
      _wrap(
        NutritionScreen(
          loader: () async => const NutritionDiary(
            date: '2026-12-30',
            totals: NutritionTotals(),
          ),
        ),
        bindings: bindings,
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Pisang'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Pisang'));
    await tester.pumpAndSettle();
    expect(find.text('Pisang'), findsOneWidget);
    expect(find.textContaining('USDA FDC #173944'), findsOneWidget);

    await tester.tap(find.text('Pisang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('150g'));
    await tester.pump();
    expect(find.textContaining('134 kalori'), findsOneWidget);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(loggedBody?['source'], 'usda_fdc');
    expect(loggedBody?['calories'], 133.5);
    expect(loggedBody?['servingSize'], '150 g');
  });

  testWidgets('Wear OS Calm, Sleep, and Nutrition screens work', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(240, 320);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Map<String, dynamic>? loggedBody;
    final client = ApiClient(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        if (request.url.path == '/api/nutrition/foods') {
          return http.Response(
            jsonEncode({
              'query': '',
              'source': 'food_catalog',
              'items': [
                {
                  'id': 'usda_173944',
                  'externalCode': '173944',
                  'name': 'Pisang',
                  'datasetSource': 'usda_fdc',
                  'defaultMealType': 'snack',
                  'caloriesPer100g': 89.0,
                  'proteinPer100g': 1.09,
                  'carbsPer100g': 22.8,
                  'fatPer100g': 0.33,
                  'defaultServingG': 100.0,
                  'servingLabel': '100 g',
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/nutrition' && request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'date': '2026-12-30',
              'totals': {
                'calories': 300,
                'proteinG': 20,
                'carbsG': 30,
                'fatG': 10,
              },
              'entries': [],
            }),
            200,
          );
        }
        if (request.url.path == '/api/nutrition' && request.method == 'POST') {
          loggedBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            jsonEncode({
              'id': 'n1',
              'mealType': loggedBody!['mealType'],
              'name': loggedBody!['name'],
              'calories': loggedBody!['calories'],
              'source': loggedBody!['source'],
            }),
            200,
          );
        }
        if (request.url.path == '/api/nutrition/water' &&
            request.method == 'GET') {
          return http.Response(
            jsonEncode({'date': '2026-12-30', 'totalMl': 500, 'entries': []}),
            200,
          );
        }
        if (request.url.path == '/api/nutrition/analysis') {
          return http.Response(
            jsonEncode({
              'status': 'ok',
              'modelType': 'MLPRegressor+GradientBoosting',
              'dailyWaterTargetMl': 2400,
              'remainingWaterMl': 1900,
              'recommendedServingSizesMl': [180, 360],
              'dailyCalorieTarget': 2100,
              'remainingCalories': 1800,
              'summary':
                  'Target AI: 2400 ml air (sisa 1900 ml) & 2100 kalori/hari.',
            }),
            200,
          );
        }
        if (request.url.path == '/api/nutrition/water' &&
            request.method == 'POST') {
          return http.Response(
            jsonEncode({'id': 'w1', 'amountMl': 180, 'source': 'wearable'}),
            200,
          );
        }
        return http.Response('{}', 200);
      }),
    );
    final bindings = AppBindings(
      apiClient: client,
      authService: _FakeAuthService(),
    );

    await tester.pumpWidget(
      _wrap(const WearNutritionScreen(), bindings: bindings, isWatch: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('300'), findsOneWidget);
    expect(find.text('500'), findsOneWidget);
    expect(find.textContaining('Quick Meal'), findsNothing);
    expect(find.text('+250 ml'), findsNothing);
    expect(find.text('+500 ml'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('+180 ml'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('+180 ml'));
    await tester.pumpAndSettle();
    expect(find.text('+180 ml'), findsOneWidget);
    await tester.tap(find.text('+180 ml'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 800));
    await tester.pumpAndSettle();
    expect(find.text('680'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Pisang'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Pisang'));
    await tester.pumpAndSettle();
    expect(loggedBody?['source'], 'usda_fdc');
    expect(loggedBody?['name'], 'Pisang');
    await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(find.text('389'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(const WearSleepScreen(), bindings: bindings, isWatch: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mulai Tidur'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(const WearCalmScreen(), bindings: bindings, isWatch: true),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mulai Sesi'), findsOneWidget);
  });
}
