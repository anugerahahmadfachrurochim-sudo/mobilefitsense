import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/notifications/models/app_notification.dart';
import 'package:mobile/features/notifications/models/notification_feed.dart';
import 'package:mobile/data/services/preferences_service.dart';
import 'package:mobile/features/notifications/screens/connection_status_screen.dart';
import 'package:mobile/features/notifications/screens/emergency_guidance_screen.dart';
import 'package:mobile/features/notifications/screens/health_notification_screen.dart';
import 'package:mobile/features/notifications/screens/notification_controls_screen.dart';
import 'package:mobile/features/notifications/screens/quiet_hours_screen.dart';
import 'package:mobile/localization/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  testWidgets('notification controls show the unread server inbox', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        NotificationControlsScreen(
          loader: () async => const NotificationFeed(
            unreadCount: 2,
            items: [
              AppNotification(
                id: 'n1',
                category: 'insight',
                title: 'Tingkatkan aktivitas',
                body: 'Jalan 20 menit.',
                route: '',
                isRead: false,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kontrol Notifikasi'), findsOneWidget);
    expect(find.text('2 notifikasi belum dibaca'), findsOneWidget);
    expect(find.text('Tingkatkan aktivitas'), findsOneWidget);
  });

  testWidgets('health notification page lists alerts with the disclaimer', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        HealthNotificationScreen(
          loader: () async => const [
            HealthAlertModel(
              id: 'a1',
              category: 'heart_rate',
              severity: HealthAlertSeverity.high,
              title: 'Detak jantung tinggi',
              message: '102 bpm',
              recommendedAction: 'Ukur ulang.',
              disclaimer: 'Bukan diagnosis.',
              detectedAt: null,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifikasi Kesehatan'), findsOneWidget);
    expect(find.text('Detak jantung tinggi'), findsOneWidget);
    expect(find.text('102 bpm'), findsOneWidget);
    expect(find.text('Bukan diagnosis.'), findsOneWidget);
  });

  testWidgets('connection page reports the backend state', (tester) async {
    await tester.pumpWidget(app(const ConnectionStatusScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Koneksi'), findsOneWidget);
    expect(find.text('Backend tidak terjangkau.'), findsOneWidget);
    expect(find.text('Periksa lagi'), findsOneWidget);
  });

  testWidgets('quiet hours page shows both ends', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(app(const QuietHoursScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Jam Tenang'), findsOneWidget);
    expect(find.text('Aktifkan jam tenang'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
    expect(find.text('22:00'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
  });

  test('quiet hours window wraps midnight and follows the switch', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = PreferencesService();
    await preferences.saveQuietHours(22 * 60, 7 * 60);
    await preferences.saveQuietHoursEnabled(true);

    expect(
      await preferences.isQuietHoursActive(now: DateTime(2026, 12, 22, 23)),
      isTrue,
    );
    expect(
      await preferences.isQuietHoursActive(now: DateTime(2026, 12, 22, 6)),
      isTrue,
    );
    expect(
      await preferences.isQuietHoursActive(now: DateTime(2026, 12, 22, 12)),
      isFalse,
    );

    await preferences.saveQuietHoursEnabled(false);
    expect(
      await preferences.isQuietHoursActive(now: DateTime(2026, 12, 22, 23)),
      isFalse,
    );
  });

  testWidgets('emergency page shows the emergency numbers', (tester) async {
    await tester.pumpWidget(app(const EmergencyGuidanceScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Darurat: 112 · Ambulans: 119'), findsOneWidget);
  });
}
