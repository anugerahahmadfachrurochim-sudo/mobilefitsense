import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/common/widgets/app_sheets.dart';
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

  Widget opener(Future<void> Function(BuildContext context) open) {
    return Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => open(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
  }

  testWidgets('confirm sheet returns true, false and null', (tester) async {
    bool? result;

    await tester.pumpWidget(
      app(
        opener((context) async {
          result = await showAppConfirmSheet(
            context: context,
            title: 'Hapus data',
            message: 'Yakin ingin menghapus?',
            confirmLabel: 'Hapus',
            cancelLabel: 'Batal',
            destructive: true,
          );
        }),
      ),
    );

    Future<void> open() async {
      result = null;
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
    }

    await open();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(result, isTrue);

    await open();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(result, isFalse);

    await open();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('info sheet shows the message and closes', (tester) async {
    await tester.pumpWidget(
      app(
        opener(
          (context) => showAppInfoSheet(
            context: context,
            title: 'Bantuan',
            message: 'Hubungi kami lewat email.',
            closeLabel: 'Tutup',
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Bantuan'), findsOneWidget);
    expect(find.text('Hubungi kami lewat email.'), findsOneWidget);
    expect(find.text('Tutup'), findsNothing);
    expect(find.byIcon(Icons.close), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('document sheet shows scrollable content', (tester) async {
    await tester.pumpWidget(
      app(
        opener(
          (context) => showAppDocumentSheet(
            context: context,
            title: 'Kebijakan privasi',
            content: const Text('Isi kebijakan privasi.'),
            closeLabel: 'Tutup',
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Kebijakan privasi'), findsOneWidget);
    expect(find.text('Isi kebijakan privasi.'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('Tutup'), findsNothing);
  });

  testWidgets('text input sheet returns the trimmed value', (tester) async {
    String? result;

    await tester.pumpWidget(
      app(
        opener((context) async {
          result = await showAppTextInputSheet(
            context: context,
            title: 'Alamat server',
            initialValue: 'http://10.0.2.2:8081',
            saveLabel: 'Simpan',
            cancelLabel: 'Batal',
          );
        }),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  http://localhost:8081  ');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(result, 'http://localhost:8081');
  });

  testWidgets('date picker sheet returns the chosen day', (tester) async {
    DateTime? result;

    await tester.pumpWidget(
      app(
        opener((context) async {
          result = await showAppDatePickerSheet(
            context: context,
            title: 'Tanggal lahir',
            initialDate: DateTime(2000, 6, 15),
            firstDate: DateTime(1940),
            lastDate: DateTime(2013),
            saveLabel: 'Simpan',
            cancelLabel: 'Batal',
          );
        }),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDatePicker), findsOneWidget);

    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(result, DateTime(2000, 6, 20));
  });

  testWidgets('time picker sheet returns the chosen time', (tester) async {
    TimeOfDay? result;

    await tester.pumpWidget(
      app(
        opener((context) async {
          result = await showAppTimePickerSheet(
            context: context,
            title: 'Jam tenang mulai',
            initialTime: const TimeOfDay(hour: 22, minute: 0),
            saveLabel: 'Simpan',
            cancelLabel: 'Batal',
          );
        }),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('05').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('35'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(result, const TimeOfDay(hour: 5, minute: 35));
  });

  testWidgets('loading sheet blocks barrier dismissal', (tester) async {
    await tester.pumpWidget(
      app(
        opener(
          (context) => showAppLoadingSheet(context, message: 'Menyiapkan...'),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Menyiapkan...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Menyiapkan...'), findsOneWidget);

    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(BottomSheet), findsNothing);
  });
}
