import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/common/widgets/fit_sense_section_header.dart';
import 'package:mobile/common/widgets/metric_stat_card.dart';
import 'package:mobile/common/widgets/insight_card.dart';

void main() {
  testWidgets('section header renders title and optional action', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FitSenseSectionHeader(title: 'Today', actionLabel: 'See all'),
        ),
      ),
    );

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('See all'), findsOneWidget);

    final titleCenter = tester.getCenter(find.text('Today'));
    final actionCenter = tester.getCenter(find.text('See all'));
    expect(actionCenter.dy, closeTo(titleCenter.dy, 0.5));
    expect(tester.getTopRight(find.text('See all')).dx, 800);
  });

  testWidgets('metric card renders value, label, and icon as a square', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: const [
              Row(
                children: [
                  Expanded(
                    child: MetricStatCard(
                      value: '640',
                      label: 'Calories',
                      icon: Icons.local_fire_department_outlined,
                      square: true,
                    ),
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: MetricStatCard(
                      value: '72',
                      label: 'bpm average',
                      icon: Icons.favorite_border,
                      square: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('640'), findsOneWidget);
    expect(find.text('Calories'), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department_outlined), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      final cardFinder = find.byType(MetricStatCard).at(i);
      final cardSize = tester.getSize(
        find.descendant(of: cardFinder, matching: find.byType(Card)),
      );
      expect(cardSize.width, closeTo(cardSize.height, 0.01));
    }

    final firstCard = find.byType(MetricStatCard).first;
    final cardCenterY = tester
        .getCenter(find.descendant(of: firstCard, matching: find.byType(Card)))
        .dy;
    final contentCenterY = tester
        .getCenter(
          find.descendant(of: firstCard, matching: find.byType(Column)).first,
        )
        .dy;
    expect(contentCenterY, closeTo(cardCenterY + 10, 0.5));

    final cardFinder = find.descendant(
      of: firstCard,
      matching: find.byType(Card),
    );
    final cardBottom = tester.getBottomLeft(cardFinder).dy;
    final cardCenterX = tester.getCenter(cardFinder).dx;
    final labelFinder = find.text('Calories');
    expect(tester.getBottomLeft(labelFinder).dy, closeTo(cardBottom - 12, 0.5));
    expect(tester.getCenter(labelFinder).dx, closeTo(cardCenterX, 0.5));
  });

  testWidgets('insight card chevron opens the insight detail', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InsightCard(
            title: 'Recovery',
            summary: 'Take a lighter day today.',
            onTap: () => opened++,
          ),
        ),
      ),
    );

    expect(find.text('Recovery'), findsOneWidget);
    expect(find.text('Take a lighter day today.'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(IconButton), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right));
    expect(opened, 1);
  });
}
