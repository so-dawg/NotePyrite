import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/widgets/shared/streak_card.dart';

void main() {
  testWidgets('shows current and best streak', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: StreakCard(currentStreak: 4, bestStreak: 7)),
      ),
    );

    expect(find.text('Writing streak'), findsOneWidget);
    expect(find.text('Current: 4 days'), findsOneWidget);
    expect(find.text('Best: 7 days'), findsOneWidget);
  });

  testWidgets('uses singular label for one day', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: StreakCard(currentStreak: 1, bestStreak: 1)),
      ),
    );

    expect(find.text('Current: 1 day'), findsOneWidget);
    expect(find.text('Best: 1 day'), findsOneWidget);
  });
}
