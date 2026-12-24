import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/data/models/support_models.dart';
import 'package:mobile/features/personalization/screens/settings/help/support/technical/technical_issue_screen.dart';

void main() {
  testWidgets('technical issue screen shows diagnostics and the report form', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TechnicalIssueScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Masalah Teknis'), findsOneWidget);
    expect(find.text('Diagnostik perangkat'), findsOneWidget);
    expect(find.textContaining('Platform:'), findsOneWidget);
    expect(find.text('Kirim pesan dukungan'), findsOneWidget);
    expect(find.text('Kirim pesan'), findsOneWidget);
  });

  testWidgets('technical report reaches the submit callback', (tester) async {
    SupportRequestInput? sent;
    await tester.pumpWidget(
      MaterialApp(
        home: TechnicalIssueScreen(
          submit: (input) async {
            sent = input;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Crash saat buka');
    await tester.enterText(
      find.byType(TextFormField).last,
      'Aplikasi menutup sendiri setelah splash.',
    );
    await tester.ensureVisible(find.text('Kirim pesan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim pesan'));
    await tester.pumpAndSettle();

    expect(sent?.category, 'technical');
    expect(sent?.subject, 'Crash saat buka');
    expect(sent?.message, 'Aplikasi menutup sendiri setelah splash.');
    expect(find.text('Pesan dukungan terkirim.'), findsOneWidget);
  });
}
