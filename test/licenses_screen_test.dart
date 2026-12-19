import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/features/personalization/screens/settings/licenses_screen.dart';

void main() {
  testWidgets('licenses are deduplicated, expandable, and searchable', (
    tester,
  ) async {
    LicenseRegistry.reset();
    LicenseRegistry.addLicense(() async* {
      yield const LicenseEntryWithLineBreaks([
        'pkg_alpha',
        'pkg_gamma',
      ], 'ALPHA license.');
      yield const LicenseEntryWithLineBreaks(['pkg_beta'], 'BETA license.');
      yield const LicenseEntryWithLineBreaks(['pkg_delta'], 'ALPHA license.');
    });

    await tester.pumpWidget(const MaterialApp(home: LicensesScreen()));
    await tester.pumpAndSettle();

    // Two unique license texts -> two cards; identical text is merged.
    expect(find.byType(ExpansionTile), findsNWidgets(2));
    expect(find.text('3 paket'), findsOneWidget);

    // Expanding a card shows its own text and the packages that use it.
    await tester.tap(find.text('ALPHA license.'));
    await tester.pumpAndSettle();
    expect(find.text('pkg_alpha'), findsOneWidget);
    expect(find.text('pkg_gamma'), findsOneWidget);
    expect(find.text('pkg_delta'), findsOneWidget);
    final expanded = tester
        .widgetList<SelectableText>(find.byType(SelectableText))
        .map((widget) => widget.data)
        .toList();
    expect(expanded, ['ALPHA license.']);

    // Search by package name narrows the list.
    await tester.enterText(find.byType(TextField), 'pkg_beta');
    await tester.pumpAndSettle();
    expect(find.byType(ExpansionTile), findsOneWidget);
  });
}
