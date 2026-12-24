import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/screens/note_editor_screen.dart';
import 'package:notepyrite/screens/notes_screen.dart';
import 'package:notepyrite/service/note_service.dart';

// Fake photo picker so tests never need a real phone gallery.
class FakeImagePicker extends ImagePicker {
  FakeImagePicker(this.path);

  final String path;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    return XFile(path);
  }
}

Widget _newNoteEditor(NoteService service, {ImagePicker? imagePicker}) {
  return MaterialApp(
    home: NoteEditorScreen(noteService: service, imagePicker: imagePicker),
  );
}

// Finds one toolbar button by its visible label.
Finder tool(String label) => find.byKey(Key('tool_$label'));

void main() {
  testWidgets('all editing tools live in one wrapped toolbar', (
    WidgetTester tester,
  ) async {
    final service = NoteService(NoteBook());
    await tester.pumpWidget(_newNoteEditor(service));

    for (final label in [
      'Checklist',
      'Bold',
      'Highlight',
      'Bullet list',
      'Numbered list',
      'Heading',
      'Pin note',
      'Tags',
      'Undo',
      'Redo',
      'Add image',
    ]) {
      expect(find.text(label), findsOneWidget, reason: 'Missing tool: $label');
    }
    expect(find.text('Preview'), findsNothing);

    // All tools are in one wrapped toolbar (no hidden horizontal scrolling).
    final wraps = tester.widgetList<Wrap>(find.byType(Wrap));
    expect(wraps.any((wrap) => wrap.children.length == 11), isTrue);
  });

  testWidgets('bold, highlight, bullet, numbered and heading format the body', (
    WidgetTester tester,
  ) async {
    final service = NoteService(NoteBook());
    await tester.pumpWidget(_newNoteEditor(service));

    final body = find.byType(TextField).at(1);
    await tester.enterText(body, 'Important idea');
    // Select "Important" (offsets 0..9).
    tester.widget<TextField>(body).controller!.selection = const TextSelection(
      baseOffset: 0,
      extentOffset: 9,
    );
    await tester.pump();

    await tester.tap(tool('Bold'));
    await tester.pump();
    expect(
      tester.widget<TextField>(body).controller!.text,
      '**Important** idea',
    );

    // Select "idea" and highlight it.
    tester.widget<TextField>(body).controller!.selection = const TextSelection(
      baseOffset: 14,
      extentOffset: 18,
    );
    await tester.pump();
    await tester.tap(tool('Highlight'));
    await tester.pump();
    expect(
      tester.widget<TextField>(body).controller!.text,
      '**Important** ==idea==',
    );

    // Apply a bullet list to the line, then switch to numbered, then heading.
    await tester.tap(tool('Bullet list'));
    await tester.pump();
    expect(
      tester.widget<TextField>(body).controller!.text,
      '- **Important** ==idea==',
    );

    await tester.tap(tool('Numbered list'));
    await tester.pump();
    expect(
      tester.widget<TextField>(body).controller!.text,
      '1. **Important** ==idea==',
    );

    await tester.tap(tool('Heading'));
    await tester.pump();
    expect(
      tester.widget<TextField>(body).controller!.text,
      '## **Important** ==idea==',
    );
  });

  testWidgets('checklist tool toggles a checklist without fake checks', (
    WidgetTester tester,
  ) async {
    final service = NoteService(NoteBook());
    await tester.pumpWidget(_newNoteEditor(service));

    expect(find.byIcon(Icons.check), findsNothing);
    await tester.tap(tool('Checklist'));
    await tester.pump();
    expect(find.text('Add item'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNothing);

    // No "Checklist" line is inserted into the note text.
    await tester.enterText(find.byType(TextField).at(0), 'Groceries');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Pick up milk and bread.',
    );
    await tester.enterText(find.byType(TextField).at(2), 'Oat milk');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = service.noteBook.notes.single;
    expect(saved.text, 'Pick up milk and bread.');
    expect(saved.checklistHeading, '');
    expect(saved.checklist.single.label, 'Oat milk');
    expect(saved.closingLine, '');
  });

  testWidgets('all tools are reachable on a narrow phone with keyboard open', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 3, 568 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.viewInsets = FakeViewPadding(bottom: 260 * 3);
    addTearDown(tester.view.reset);

    final service = NoteService(NoteBook());
    await tester.pumpWidget(_newNoteEditor(service));

    // Every tool button stays inside the screen, so none are hidden.
    for (final label in [
      'Checklist',
      'Bold',
      'Highlight',
      'Bullet list',
      'Numbered list',
      'Heading',
      'Pin note',
      'Tags',
      'Undo',
      'Redo',
      'Add image',
    ]) {
      final rect = tester.getRect(tool(label));
      expect(rect.left >= 0 && rect.right <= 320, isTrue, reason: label);
      expect(rect.top >= 0 && rect.bottom <= 568 - 260, isTrue, reason: label);
    }

    // Tapping a tool still works with the keyboard open.
    await tester.tap(tool('Pin note'));
    await tester.pump();
    expect(find.text('Unpin note'), findsOneWidget);
  });

  testWidgets('undo and redo reverse formatting changes', (
    WidgetTester tester,
  ) async {
    final service = NoteService(NoteBook());
    await tester.pumpWidget(_newNoteEditor(service));

    final body = find.byType(TextField).at(1);
    await tester.enterText(body, 'Hello world');
    tester.widget<TextField>(body).controller!.selection =
        const TextSelection.collapsed(offset: 0);
    await tester.pump();

    await tester.tap(tool('Bold'));
    await tester.pump();
    expect(tester.widget<TextField>(body).controller!.text, '****Hello world');

    await tester.tap(tool('Undo'));
    await tester.pump();
    expect(tester.widget<TextField>(body).controller!.text, 'Hello world');

    await tester.tap(tool('Redo'));
    await tester.pump();
    expect(tester.widget<TextField>(body).controller!.text, '****Hello world');
  });

  testWidgets('pin, tags and photo are saved with the note', (
    WidgetTester tester,
  ) async {
    final service = NoteService(NoteBook());
    final photo = '${Directory.systemTemp.path}/photo.jpg';
    await tester.pumpWidget(
      _newNoteEditor(service, imagePicker: FakeImagePicker(photo)),
    );

    await tester.enterText(find.byType(TextField).at(0), 'Trip plans');
    await tester.enterText(
      find.byType(TextField).at(1),
      'Pack the camera and leave early.',
    );

    await tester.tap(tool('Pin note'));
    await tester.pump();
    await tester.tap(tool('Tags'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'ideas');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(tool('Add image'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = service.noteBook.notes.single;
    expect(saved.isPinned, isTrue);
    expect(saved.tags, ['#ideas']);
    expect(saved.imagePaths, [photo]);
  });

  testWidgets('formatting shows directly in the editor (no preview mode)', (
    WidgetTester tester,
  ) async {
    final service = NoteService(NoteBook());
    await tester.pumpWidget(_newNoteEditor(service));

    final body = find.byType(TextField).at(1);
    await tester.enterText(body, 'A bold day');
    tester.widget<TextField>(body).controller!.selection = const TextSelection(
      baseOffset: 2,
      extentOffset: 6,
    );
    await tester.pump();
    await tester.tap(tool('Bold'));
    await tester.pump();

    // No preview/edit mode button.
    expect(find.text('Preview'), findsNothing);
    expect(find.text('Edit'), findsNothing);

    // The text is formatted in place (markers hidden by the controller style).
    final controller = tester.widget<TextField>(body).controller!;
    expect(controller.text, 'A **bold** day');
    final span = controller.buildTextSpan(
      context: tester.element(body),
      style: const TextStyle(fontSize: 15),
      withComposing: false,
    );
    final spans = <TextSpan>[];
    void collect(InlineSpan s) {
      if (s is TextSpan) {
        spans.add(s);
        s.children?.forEach(collect);
      }
    }

    collect(span);
    final bold = spans.firstWhere((s) => s.text == 'bold');
    expect(bold.style?.fontWeight, FontWeight.w700);
    // Marker characters stay in the text (stable editing) but are invisible.
    final marker = spans.firstWhere((s) => s.text == '**');
    expect(marker.style?.color, Colors.transparent);
  });

  testWidgets('pinned notes appear at the top of the home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: NotesScreen()));

    // Pin the second sample note from its editor.
    await tester.tap(find.text('A few ideas for the weekend'));
    await tester.pumpAndSettle();
    await tester.tap(tool('Pin note'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final titles = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .whereType<String>()
        .toList();
    expect(
      titles.indexOf('A few ideas for the weekend') <
          titles.indexOf('Small things, good days'),
      isTrue,
    );
  });
}
