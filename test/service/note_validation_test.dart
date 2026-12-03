import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/service/note_exception.dart';
import 'package:notepyrite/service/note_service.dart';

void main() {
  group('note validation', () {
    test('rejects a note when both title and text are empty', () {
      final book = NoteBook();
      final service = NoteService(book);

      expect(
        () => service.createNote('', ''),
        throwsA(
          isA<NoteException>().having(
            (error) => error.message,
            'message',
            'Please write something.',
          ),
        ),
      );
      expect(book.notes, isEmpty);
    });

    test('rejects an empty title when text is present', () {
      final book = NoteBook();
      final service = NoteService(book);

      expect(
        () => service.createNote('   ', 'Some text'),
        throwsA(
          isA<NoteException>().having(
            (error) => error.message,
            'message',
            'Title cannot be empty',
          ),
        ),
      );
      expect(book.notes, isEmpty);
    });

    test('saves a title with exactly 50 characters', () {
      final book = NoteBook();
      final service = NoteService(book);
      final String title = List.filled(50, 'a').join();

      service.createNote(title, 'Some text');

      expect(book.notes, hasLength(1));
      expect(book.notes.single.title.length, 50);
    });

    test('rejects a title longer than 50 characters', () {
      final book = NoteBook();
      final service = NoteService(book);
      final String title = List.filled(51, 'a').join();

      expect(
        () => service.createNote(title, 'Some text'),
        throwsA(
          isA<NoteException>().having(
            (error) => error.message,
            'message',
            'Title is too long (max 50 characters)',
          ),
        ),
      );
      expect(book.notes, isEmpty);
    });
  });

  group('note identity', () {
    test('editing keeps the original id and createdAt', () {
      final book = NoteBook();
      final service = NoteService(book);
      service.createNote('Old title', 'Old text');
      final original = book.notes.single;

      service.editNote(original.id, 'New title', 'New text');

      final updated = book.notes.single;
      expect(updated.id, original.id);
      expect(updated.createdAt, original.createdAt);
      expect(updated.title, 'New title');
      expect(updated.text, 'New text');
    });

    test('a new note uses the current time, not the app-start time', () async {
      await Future<void>.delayed(const Duration(milliseconds: 5));

      final DateTime before = DateTime.now();
      final note = Note(title: 'Title', text: 'Text');
      final DateTime after = DateTime.now();

      expect(note.createdAt.isBefore(before), isFalse);
      expect(note.createdAt.isAfter(after), isFalse);
    });

    test('duplicates still throw the exact message', () {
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
  });
}
