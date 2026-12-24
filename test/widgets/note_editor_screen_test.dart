import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/screens/note_editor_screen.dart';
import 'package:notepyrite/service/note_service.dart';

const String sampleText =
    'I want to make more room for the little things that make an ordinary day feel good.\n\n'
    'More slow mornings. More walks without a destination. More making time to make.';

Widget _editorFor(NoteService service, String noteId) {
  final note = service.noteBook.findById(noteId)!;
  return MaterialApp(
    home: NoteEditorScreen(
      noteService: service,
      noteId: note.id,
      initialTitle: note.title,
      initialText: note.text,
    ),
  );
}

NoteService _serviceWithSampleNote() {
  final book = NoteBook();
  final service = NoteService(book);
  final note = Note(
    title: 'Small things, good days',
    text: sampleText,
    checklistHeading: 'A few things to come back to',
    checklist: const [
      ChecklistItem(label: 'Leave my phone behind on a walk', isChecked: true),
      ChecklistItem(label: 'Write a page, just for me'),
      ChecklistItem(label: 'Make something with my hands'),
    ],
    closingLine: 'Less rushing. More noticing.',
    createdAt: DateTime(2026, 12, 3, 9, 30),
  );
  book.add(note);
  return service;
}

void main() {
  testWidgets('shows the designed Edit note layout', (
    WidgetTester tester,
  ) async {
    final service = _serviceWithSampleNote();
    await tester.pumpWidget(
      _editorFor(service, service.noteBook.notes.single.id),
    );

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('NOTE'), findsOneWidget);
    expect(find.text('Last saved 9:30 AM'), findsOneWidget);
    expect(find.text('December 3, 2026 · 9:30 AM'), findsOneWidget);
    expect(find.text('Small things, good days'), findsOneWidget);
    final bodyField = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(
      bodyField.controller!.text,
      contains(
        'I want to make more room for the little things that make an ordinary day feel good.',
      ),
    );
    expect(
      bodyField.controller!.text,
      contains('More slow mornings. More walks without a destination.'),
    );
    expect(find.text('A few things to come back to'), findsOneWidget);
    expect(find.text('Leave my phone behind on a walk'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.text('Write a page, just for me'), findsOneWidget);
    expect(find.text('Make something with my hands'), findsOneWidget);
    expect(find.text('Less rushing. More noticing.'), findsOneWidget);
    expect(bodyField.controller!.text, isNot(contains('Checklist')));
    expect(bodyField.controller!.text, isNot(contains('✓')));
    expect(find.text('59 words'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('checklist items can be tapped and checked state is saved', (
    WidgetTester tester,
  ) async {
    final service = _serviceWithSampleNote();
    final id = service.noteBook.notes.single.id;
    await tester.pumpWidget(_editorFor(service, id));

    Future<void> tapCheckbox(int index) async {
      final row = find.byType(InkWell).at(index);
      final box = find
          .descendant(of: row, matching: find.byType(Container))
          .first;
      await tester.tap(box);
      await tester.pump();
    }

    // Sample item 0 starts checked; item 1 starts unchecked.
    expect(service.noteBook.findById(id)!.checklist[0].isChecked, isTrue);
    await tapCheckbox(1); // Check item 1
    await tapCheckbox(0); // Uncheck item 0
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = service.noteBook.findById(id)!;
    expect(saved.text, isNot(contains('✓')));
    expect(saved.checklist[0].isChecked, isFalse);
    expect(saved.checklist[1].isChecked, isTrue);
  });

  testWidgets(
    'a checklist added to a new note has nothing checked by default',
    (WidgetTester tester) async {
      final book = NoteBook();
      final service = NoteService(book);
      await tester.pumpWidget(
        MaterialApp(home: NoteEditorScreen(noteService: service)),
      );

      await tester.enterText(find.byType(TextField).at(0), 'Groceries');
      await tester.enterText(
        find.byType(TextField).at(1),
        'Things to pick up on the way home.',
      );
      // Checklist is added from the toolbar (not a link under the text).
      await tester.tap(find.byKey(const Key('tool_Checklist')));
      await tester.pump();
      await tester.enterText(find.byType(TextField).at(2), 'Buy coffee');
      await tester.pump();

      expect(find.byIcon(Icons.check), findsNothing);

      // Check the new item, then save.
      await tester.tap(
        find
            .descendant(
              of: find.byType(InkWell).first,
              matching: find.byType(Container),
            )
            .first,
      );
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(book.notes.single.text, isNot(contains('Checklist')));
      expect(book.notes.single.checklist.single.label, 'Buy coffee');
      expect(book.notes.single.checklist.single.isChecked, isTrue);
    },
  );

  testWidgets('title and body edits are saved via NoteService', (
    WidgetTester tester,
  ) async {
    final service = _serviceWithSampleNote();
    await tester.pumpWidget(
      _editorFor(service, service.noteBook.notes.single.id),
    );

    // TextField 0 is the title, 1 is the body, 2 is the closing line.
    await tester.enterText(find.byType(TextField).first, 'Even better days');
    await tester.enterText(
      find.byType(TextField).at(1),
      'A shorter note body for testing.',
    );
    await tester.pump();
    expect(find.text('A shorter note body for testing.'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(service.noteBook.notes.single.title, 'Even better days');
    expect(
      service.noteBook.notes.single.text,
      contains('A shorter note body for testing.'),
    );
  });

  testWidgets('Delete asks for confirmation first', (
    WidgetTester tester,
  ) async {
    final service = _serviceWithSampleNote();
    final id = service.noteBook.notes.single.id;
    await tester.pumpWidget(_editorFor(service, id));

    await tester.ensureVisible(find.text('Delete'));
    await tester.pump();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this note?'), findsOneWidget);

    await tester.tap(find.text('Keep note'));
    await tester.pumpAndSettle();
    expect(service.noteBook.findById(id), isNotNull);

    await tester.ensureVisible(find.text('Delete'));
    await tester.pump();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete note'));
    await tester.pumpAndSettle();

    expect(service.noteBook.findById(id), isNull);
  });

  testWidgets('fits a narrow phone with the keyboard open', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 3, 568 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.viewInsets = FakeViewPadding(bottom: 260 * 3);
    addTearDown(tester.view.reset);

    final service = _serviceWithSampleNote();
    await tester.pumpWidget(
      _editorFor(service, service.noteBook.notes.single.id),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Save'), findsOneWidget);
  });
}
