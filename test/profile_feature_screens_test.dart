import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/personalization/screens/edit_profile/edit_profile_screen.dart';
import 'package:mobile/features/personalization/screens/field_profile/profile_field_screen.dart';
import 'package:mobile/features/personalization/models/profile_models.dart';
import 'package:mobile/features/personalization/screens/profile_screen.dart';
import 'package:mobile/features/personalization/screens/settings/help/help_about_screen.dart';
import 'package:mobile/features/personalization/screens/settings/notification_settings_screen.dart';
import 'package:mobile/features/personalization/screens/settings/privacy_security_screen.dart';

void main() {
  testWidgets('profile screen exposes account and settings sections', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Informasi akun'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Pengaturan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Pengaturan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Keluar'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('edit profile screen renders a complete editable form', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: EditProfileScreen()));

    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Nama depan'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Simpan perubahan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Simpan perubahan'), findsOneWidget);
  });

  testWidgets('profile field screen renders field-specific content', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ProfileFieldScreen(fieldKey: 'gender')),
    );

    expect(find.text('Gender'), findsOneWidget);
    expect(find.text('Pilih gender'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('profile settings shortcuts open their feature screens', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Notifikasi'),
      400,
      scrollable: scrollable,
    );
    await tester.ensureVisible(find.text('Notifikasi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationSettingsScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(NotificationSettingsScreen))).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Privasi dan keamanan'),
      400,
      scrollable: scrollable,
    );
    await tester.ensureVisible(find.text('Privasi dan keamanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privasi dan keamanan'));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacySecurityScreen), findsOneWidget);
    Navigator.of(tester.element(find.byType(PrivacySecurityScreen))).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Pusat bantuan'),
      400,
      scrollable: scrollable,
    );
    await tester.ensureVisible(find.text('Pusat bantuan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pusat bantuan'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpAboutScreen), findsOneWidget);
  });

  testWidgets('edit profile hydrates fields from the backend profile', (
    tester,
  ) async {
    final profile = ProfileDraft(
      firstName: 'Ayu',
      middleName: 'Sari',
      lastName: 'Pratama',
      username: 'ayu.pratama',
      birthPlace: 'Bandung',
      birthDate: DateTime(1995, 4, 12),
      gender: 'female',
      heightCm: 165,
      weightKg: 58,
      activityLevel: 'active',
      goal: 'build_muscle',
      bio: 'Tetap konsisten.',
    );

    await tester.pumpWidget(
      MaterialApp(home: EditProfileScreen(profileLoader: () async => profile)),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextFormField, 'Ayu'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'ayu.pratama'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Perempuan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Perempuan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Aktif'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Aktif'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Membangun otot'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Membangun otot'), findsOneWidget);
  });

  testWidgets('profile screen uses backend profile completion', (tester) async {
    final profile = const ProfileDraft(
      firstName: 'Ayu',
      lastName: 'Pratama',
      username: 'ayu',
      gender: 'female',
      heightCm: 165,
      weightKg: 58,
      activityLevel: 'active',
      goal: 'maintain',
    );

    await tester.pumpWidget(
      MaterialApp(home: ProfileScreen(profileLoader: () async => profile)),
    );
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });
}
