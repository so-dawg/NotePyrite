import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/service/note_exception.dart';
import 'package:notepyrite/service/note_service.dart';

void main() {
  group('duplicate saving', () {
    test('saves when only the title matches an existing note', () {
      final book = NoteBook();
      final service = NoteService(book);

      service.createNote('Exam', 'one two three');
      service.createNote('Exam', 'completely different text');

      expect(book.notes, hasLength(2));
    });

    test('saves when only the text matches an existing note', () {
      final book = NoteBook();
      final service = NoteService(book);

      service.createNote('Exam', 'one two three');
      service.createNote('Quiz', 'one two three');

      expect(book.notes, hasLength(2));
    });

    test('rejects same title and text ignoring spaces and case', () {
      final book = NoteBook();
      final service = NoteService(book);
      service.createNote('Exam', 'one two three');

      expect(
        () => service.createNote('e x a m', 'ONE TWO THREE'),
        throwsA(
          isA<DuplicateNoteException>().having(
            (error) => error.message,
            'message',
            'This note already exists.',
          ),
        ),
      );
      expect(book.notes, hasLength(1));
    });

    test(
      'editing into another note is rejected but editing itself is allowed',
      () {
        final book = NoteBook();
        final service = NoteService(book);

        service.createNote('Exam', 'one two three');
        service.createNote('Draft', 'four five six');
        final editingId = book.notes.last.id;

        expect(
          () => service.editNote(editingId, 'Exam', 'one two three'),
          throwsA(isA<DuplicateNoteException>()),
        );

        service.editNote(editingId, 'Draft', 'four five six seven');
        expect(book.notes.last.text, 'four five six seven');
      },
    );
  });
}
