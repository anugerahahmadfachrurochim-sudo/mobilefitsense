import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/personalization/screens/settings/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('settings screen exposes detailed account, health, and privacy '
      'sections', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Informasi akun'), findsOneWidget);
    expect(find.text('Edit profil'), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Pengingat latihan'), findsOneWidget);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Privasi dan keamanan'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Privasi dan keamanan'), findsOneWidget);
    expect(find.text('Kebijakan privasi'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Bantuan & tentang'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Bantuan & tentang'), findsOneWidget);
    expect(find.text('Lisensi open source'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Keluar'),
      300,
      scrollable: scrollable,
    );
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('notification switches persist through preferences', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'fitsense_notify_workout': false});
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.pumpAndSettle();

    final workout = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Pengingat latihan'),
    );
    expect(workout.value, isFalse);

    await tester.tap(
      find.widgetWithText(SwitchListTile, 'Peringatan kesehatan'),
    );
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('fitsense_notify_health'), isFalse);
  });
}
