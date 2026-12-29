import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/home/models/home_model.dart';
import 'package:mobile/features/home/screens/home_screen.dart';
import 'package:mobile/common/widgets/insight_card.dart';
import 'package:mobile/common/widgets/loading_skeleton.dart';

class _FakeUser extends Fake implements User {
  @override
  String? get displayName => 'Test Runner';

  @override
  String? get email => 'test@example.com';

  @override
  String? get photoURL => null;
}

HomeModel _homeModel() => HomeModel(
  date: DateTime(2026, 12, 11),
  activeMinutes: 126,
  caloriesBurned: 640,
  completedWorkouts: 3,
  activeDays: 4,
  averageHeartRate: 72,
  consistencyPercent: 75,
  insights: const [
    InsightModel(
      id: '',
      category: 'consistency',
      priority: 'low',
      title: 'Keep going',
      summary: 'Your rhythm is building.',
      evidence: ['3 sessions'],
      recommendedActions: ['Recover'],
      disclaimer: 'Not a diagnosis.',
      modelVersion: 'rules-v1',
    ),
  ],
);

Widget _app(Future<HomeModel> Function() loader) {
  return MaterialApp(
    home: HomeScreen(user: _FakeUser(), homeLoader: loader),
  );
}

void main() {
  testWidgets('home shows backend metrics and insight', (tester) async {
    await tester.pumpWidget(_app(() async => _homeModel()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.textContaining('75%'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('640'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('640'), findsOneWidget);
    expect(find.text('72'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('126'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('126'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Keep going'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Keep going'), findsOneWidget);
  });

  testWidgets('home insight chevron opens that insight detail', (tester) async {
    await tester.pumpWidget(_app(() async => _homeModel()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.scrollUntilVisible(
      find.text('Keep going'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final chevron = find.descendant(
      of: find.byType(InsightCard),
      matching: find.byIcon(Icons.chevron_right),
    );
    await tester.tap(chevron.first);
    await tester.pumpAndSettle();

    expect(find.text('Tindakan disarankan'), findsOneWidget);
    expect(find.text('• Recover'), findsOneWidget);
  });

  testWidgets('home shows error state and retry reloads data', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _app(() async {
        calls++;
        if (calls == 1) throw StateError('network down');
        return _homeModel();
      }),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Gagal memuat beranda'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(calls, 2);
    await tester.scrollUntilVisible(
      find.text('126'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('126'), findsOneWidget);
  });

  testWidgets('home shows loading skeleton while data loads', (tester) async {
    final completer = Completer<HomeModel>();
    await tester.pumpWidget(_app(() => completer.future));
    await tester.pump();

    expect(find.byType(FitSenseLoadingSkeleton), findsWidgets);
    expect(find.text('126'), findsNothing);

    completer.complete(_homeModel());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.scrollUntilVisible(
      find.text('126'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('126'), findsOneWidget);
  });
}
