import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/common/widgets/app_options_sheet.dart';

void main() {
  Future<void> openSheet(
    WidgetTester tester,
    void Function(String?) onSelected,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () async {
                  onSelected(
                    await showAppOptionsSheet<String>(
                      context: context,
                      title: 'Pick activity',
                      searchHint: 'Search',
                      noResultsLabel: 'No results',
                      selected: 'walk',
                      options: const [
                        AppOption(value: 'walk', label: 'Walking'),
                        AppOption(value: 'run', label: 'Running'),
                        AppOption(value: 'ride', label: 'Cycling'),
                      ],
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('option sheet filters as the user types and returns a value', (
    tester,
  ) async {
    String? selected;
    await openSheet(tester, (value) => selected = value);

    expect(find.text('Walking'), findsOneWidget);
    expect(find.text('Running'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'run');
    await tester.pumpAndSettle();

    expect(find.text('Running'), findsOneWidget);
    expect(find.text('Walking'), findsNothing);
    expect(find.text('Cycling'), findsNothing);

    await tester.tap(find.text('Running'));
    await tester.pumpAndSettle();

    expect(selected, 'run');
  });

  testWidgets('option sheet reports when the search has no matches', (
    tester,
  ) async {
    await openSheet(tester, (_) {});

    await tester.enterText(find.byType(TextField), 'swimming');
    await tester.pumpAndSettle();

    expect(find.text('No results'), findsOneWidget);
  });
}
