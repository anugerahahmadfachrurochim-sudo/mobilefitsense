import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/personalization/screens/edit_profile/edit_profile_screen.dart';
import 'package:mobile/features/personalization/screens/field_profile/profile_field_screen.dart';
import 'package:mobile/features/personalization/screens/profile_screen.dart';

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

    expect(find.text('Edit profil'), findsOneWidget);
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
}
