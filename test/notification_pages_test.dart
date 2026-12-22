import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/health/models/health_model.dart';
import 'package:mobile/features/notifications/models/app_notification.dart';
import 'package:mobile/features/notifications/models/notification_feed.dart';
import 'package:mobile/features/notifications/screens/health_notification_screen.dart';
import 'package:mobile/features/notifications/screens/notification_controls_screen.dart';
import 'package:mobile/localization/app_localizations.dart';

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

    expect(find.text('Kontrol notifikasi'), findsOneWidget);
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

    expect(find.text('Notifikasi kesehatan'), findsOneWidget);
    expect(find.text('Detak jantung tinggi'), findsOneWidget);
    expect(find.text('102 bpm'), findsOneWidget);
    expect(find.text('Bukan diagnosis.'), findsOneWidget);
  });
}
