import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/security/models/security_models.dart';
import 'package:mobile/features/security/screens/private_device_screen.dart';
import 'package:mobile/features/security/screens/secure_session_screen.dart';
import 'package:mobile/localization/app_localizations.dart';

final _sessions = [
  UserSessionModel(
    id: 'u1:d1',
    deviceName: 'Android',
    platform: 'android',
    ipAddress: '10.0.2.15',
    lastSeenAt: DateTime(2026, 12, 22, 8),
  ),
  UserSessionModel(
    id: 'u1:d2',
    deviceName: 'Windows',
    platform: 'windows',
    ipAddress: '192.168.1.5',
    lastSeenAt: DateTime(2026, 12, 21, 20),
  ),
];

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

  testWidgets('secure session screen marks the current device', (tester) async {
    await tester.pumpWidget(
      app(SecureSessionScreen(loader: () async => _sessions)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sesi Yang Aman'), findsOneWidget);
    expect(find.text('Perangkat ini'), findsOneWidget);
    // Only the other session can be revoked.
    expect(find.byIcon(Icons.logout), findsOneWidget);

    await tester.tap(find.text('Windows'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Sesi'), findsOneWidget);
    expect(find.text('192.168.1.5'), findsOneWidget);
    expect(find.text('Cabut sesi'), findsOneWidget);
  });

  testWidgets('private device screen shows the device and sign-out', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(PrivateDeviceScreen(loader: () async => _sessions)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Perangkat Pribadi'), findsOneWidget);
    expect(find.text('android'), findsOneWidget);
    expect(find.text('10.0.2.15'), findsOneWidget);
    expect(find.text('Keluar dari akun'), findsOneWidget);
  });
}
