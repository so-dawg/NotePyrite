import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/service/note_service.dart';

void main() {
  group('NoteService operations', () {
    test('deleteNote removes an existing note', () {
      final book = NoteBook();
      final service = NoteService(book);
      service.createNote('A', 'hello world');
      final id = book.notes.single.id;

      final removed = service.deleteNote(id);

      expect(removed, isTrue);
      expect(book.notes, isEmpty);
    });

    test('deleteNote returns false for missing id', () {
      final book = NoteBook();
      final service = NoteService(book);

      expect(service.deleteNote('missing'), isFalse);
    });

    test('search returns all notes for empty query', () {
      final book = NoteBook();
      final service = NoteService(book);
      service.createNote('A', 'hello');
      service.createNote('B', 'world');

      expect(service.searchNotes('   ').length, 2);
    });

    test('search matches title or text case-insensitively', () {
      final book = NoteBook();
      final service = NoteService(book);
      service.createNote('Exam', 'study math');
      service.createNote('Todo', 'buy milk');

      expect(service.searchNotes('exam').single.title, 'Exam');
      expect(service.searchNotes('MILK').single.title, 'Todo');
    });

    test('search returns empty list when no note matches', () {
      final book = NoteBook();
      final service = NoteService(book);
      service.createNote('Exam', 'study math');

      expect(service.searchNotes('pizza'), isEmpty);
    });
  });
}
