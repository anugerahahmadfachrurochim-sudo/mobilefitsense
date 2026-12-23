import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/data/models/support_models.dart';
import 'package:mobile/features/personalization/screens/settings/help/support/support_form.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    ),
  );

  testWidgets('support form sends the trimmed message', (tester) async {
    SupportRequestInput? sent;
    await tester.pumpWidget(
      app(
        SupportForm(
          onSubmit: (input) async {
            sent = input;
          },
        ),
      ),
    );

    await tester.enterText(
      find.byType(TextFormField).first,
      '  Aplikasi crash  ',
    );
    await tester.enterText(
      find.byType(TextFormField).last,
      '  Aplikasi menutup sendiri setelah splash.  ',
    );
    await tester.ensureVisible(find.text('Kirim pesan'));
    await tester.tap(find.text('Kirim pesan'));
    await tester.pumpAndSettle();

    expect(sent?.subject, 'Aplikasi crash');
    expect(sent?.message, 'Aplikasi menutup sendiri setelah splash.');
    expect(sent?.category, 'general');
    expect(find.text('Pesan dukungan terkirim.'), findsOneWidget);
  });

  testWidgets('support form validates the required fields', (tester) async {
    await tester.pumpWidget(app(SupportForm(onSubmit: (_) async {})));

    await tester.ensureVisible(find.text('Kirim pesan'));
    await tester.tap(find.text('Kirim pesan'));
    await tester.pump();

    expect(find.text('Subjek wajib diisi.'), findsOneWidget);
    expect(find.text('Pesan wajib diisi.'), findsOneWidget);
  });

  testWidgets('support form reports a failed delivery', (tester) async {
    await tester.pumpWidget(
      app(
        SupportForm(
          onSubmit: (_) async {
            throw StateError('offline');
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'Aplikasi crash');
    await tester.enterText(
      find.byType(TextFormField).last,
      'Aplikasi menutup sendiri setelah splash.',
    );
    await tester.ensureVisible(find.text('Kirim pesan'));
    await tester.tap(find.text('Kirim pesan'));
    await tester.pumpAndSettle();

    expect(find.text('Pesan gagal dikirim. Coba lagi.'), findsOneWidget);
  });
}
