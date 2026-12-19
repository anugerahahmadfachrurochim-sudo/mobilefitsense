import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('FitSense opens on the splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FitSenseApp());

    expect(find.text('FitSense'), findsOneWidget);
    expect(find.text('Move smarter. Feel stronger.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pump();
    expect(find.textContaining('FitSense that'), findsOneWidget);
  });
}
