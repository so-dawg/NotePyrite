import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/screens/writing_habit_screen.dart';

void main() {
  testWidgets('shows habit layout and preview uses the chosen time', (
    WidgetTester tester,
  ) async {
    final notebook = NoteBook();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // Real notes create a real 3-day streak.
    for (int i = 0; i < 3; i++) {
      notebook.add(
        Note(
          title: 'Day $i',
          text: 'Enough words to count for this day.',
          createdAt: DateTime(today.year, today.month, today.day - i, 9, 0),
        ),
      );
    }
    notebook.streak.best = 7;

    await tester.pumpWidget(
      MaterialApp(home: WritingHabitScreen(notebook: notebook)),
    );

    expect(find.text('Writing habit'), findsWidgets);
    expect(find.text('A small moment, just for you.'), findsOneWidget);
    expect(find.text('3 days'), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget);
    expect(find.text('Current streak'), findsOneWidget);
    expect(find.text('Personal best'), findsOneWidget);
    expect(find.text('Make a little time'), findsOneWidget);
    expect(find.text('Daily reminder'), findsOneWidget);
    expect(find.text('8:00 PM'), findsNWidgets(2)); // time row + preview
    expect(find.text('REMINDER PREVIEW'), findsOneWidget);
    expect(
      find.text(
        'Time for a little writing. Capture a thought before the day ends.',
      ),
      findsOneWidget,
    );

    // Turn the switch off.
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(notebook.reminder.isOn, isFalse);

    // Pick a new time and see the preview update.
    await tester.tap(find.text('Remind me at'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    // Time picker defaults to the current reminder time; preview still shows it.
    expect(find.text('8:00 PM'), findsNWidgets(2));
  });
}
