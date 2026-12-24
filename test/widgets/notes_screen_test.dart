import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/screens/notes_screen.dart';

void main() {
  testWidgets('shows the header, streak, search and sample notes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    expect(find.text('NotePyrite'), findsOneWidget);
    expect(find.text('Your thoughts, one day at a time.'), findsOneWidget);
    expect(find.text('3-day writing streak'), findsOneWidget);
    expect(find.text("Today's writing is complete"), findsOneWidget);
    expect(find.text('7 days'), findsOneWidget);
    expect(find.text('Personal best'), findsOneWidget);
    expect(find.text('Search notes'), findsOneWidget);
    expect(find.text('All notes'), findsOneWidget);
    expect(find.text('4 notes'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Writing habit'), findsOneWidget);

    expect(find.text('Small things, good days'), findsOneWidget);
    expect(
      find.text(
        'I want to make more room for the little things that make an ordinary day feel good.',
      ),
      findsOneWidget,
    );
    expect(find.text('Today · 9:30 AM'), findsOneWidget);
    expect(find.text('Yesterday · 6:15 PM'), findsOneWidget);
    expect(find.text('A few ideas for the weekend'), findsOneWidget);
    expect(find.text('The next chapter'), findsOneWidget);
    expect(find.text('Books to get lost in'), findsOneWidget);
  });

  testWidgets('fits a narrow phone screen without overflowing', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 3, 568 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));
    expect(tester.takeException(), isNull);
  });

  testWidgets('search filters notes using NoteService', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    await tester.enterText(find.byType(TextField), 'Books');
    await tester.pump();

    expect(find.text('Books to get lost in'), findsOneWidget);
    expect(find.text('The next chapter'), findsNothing);
    expect(find.text('1 note'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    expect(find.text('No notes found'), findsOneWidget);
  });

  testWidgets('plus button saves a new note through the editor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('New note'), findsOneWidget);

    // On the editor route, TextField 0 is the title and 1 is the note text.
    await tester.enterText(find.byType(TextField).at(0), 'A brand new note');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Writing a few words to try out the editor.',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('A brand new note'), findsOneWidget);
    expect(find.text('5 notes'), findsOneWidget);
  });

  testWidgets('long-pressing a note deletes it after confirmation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    await tester.ensureVisible(find.text('The next chapter'));
    await tester.pump();
    await tester.longPress(find.text('The next chapter'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this note?'), findsOneWidget);

    await tester.tap(find.text('Delete note'));
    await tester.pumpAndSettle();

    expect(find.text('The next chapter'), findsNothing);
    expect(find.text('3 notes'), findsOneWidget);
  });

  testWidgets('a new note starts clean without any sample checklist', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // Checklist is only added from the toolbar, not from a link in the text.
    expect(find.text('Add checklist'), findsNothing);
    expect(find.text('A few things to come back to'), findsNothing);
    expect(find.byIcon(Icons.check), findsNothing);
    expect(find.text('0 words'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Fresh note');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Just a plain note with a few words.',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Fresh note'), findsOneWidget);
    expect(find.text('5 notes'), findsOneWidget);

    // Reopening the saved note must not bring back the sample checklist.
    await tester.ensureVisible(find.text('Fresh note'));
    await tester.pump();
    await tester.tap(find.text('Fresh note'));
    await tester.pumpAndSettle();
    expect(find.text('Add checklist'), findsNothing);
    expect(find.text('Add item'), findsNothing);
    expect(find.byIcon(Icons.check), findsNothing);
  });

  testWidgets(
    'tapping a note opens the designed editor and Back returns home',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

      await tester.tap(find.text('Small things, good days'));
      await tester.pumpAndSettle();

      expect(find.text('NOTE'), findsOneWidget);
      expect(find.text('Last saved 9:30 AM'), findsOneWidget);
      expect(find.text('59 words'), findsOneWidget);
      expect(find.text('A few things to come back to'), findsOneWidget);

      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();

      expect(find.text('All notes'), findsOneWidget);
      expect(find.text('4 notes'), findsOneWidget);
    },
  );

  testWidgets('deleting from the editor updates the home list and streak', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    await tester.tap(find.text('Small things, good days'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete'));
    await tester.pump();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete note'));
    await tester.pumpAndSettle();

    expect(find.text('All notes'), findsOneWidget);
    expect(find.text('3 notes'), findsOneWidget);
    expect(find.text('Small things, good days'), findsNothing);
    expect(find.text('3-day writing streak'), findsNothing);
  });

  testWidgets('checklist edits persist when reopening a note from home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    await tester.tap(find.text('Small things, good days'));
    await tester.pumpAndSettle();

    // Tap the second checklist row's checkbox to check it.
    await tester.tap(
      find
          .descendant(
            of: find.byType(InkWell).at(1),
            matching: find.byType(Container),
          )
          .first,
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Reopen the note: two items checked, and no checklist text in the body.
    await tester.tap(find.text('Small things, good days'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check), findsNWidgets(2));
    final body = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(body.controller!.text, isNot(contains('Checklist')));
    expect(body.controller!.text, isNot(contains('✓')));
  });

  testWidgets('Writing habit tab opens the habit screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    await tester.tap(find.text('Writing habit'));
    await tester.pumpAndSettle();

    expect(find.text('Writing habit'), findsWidgets);
    expect(find.text('A small moment, just for you.'), findsOneWidget);
  });
}
