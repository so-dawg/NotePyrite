import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/service/duplicate_checker.dart';
import 'package:notepyrite/service/note_exception.dart';

class NoteService {
  final NoteBook noteBook;
  final DuplicateChecker checker = DuplicateChecker();

  NoteService(this.noteBook);

  void createNote(String title, String text) {
    _validate(title, text);

    _checkDuplicate(noteBook.notes, title, text);

    noteBook.notes.add(Note(title: title, text: text));
  }

  void editNote(String id, String title, String text) {
    final oldNote = noteBook.findById(id);
    if (oldNote == null) {
      throw NoteException('Note not found');
    }

    _validate(title, text);

    _checkDuplicate(noteBook.notes, title, text, excludeId: id);

    final updated = Note(
      id: oldNote.id,
      title: title,
      text: text,
      createdAt: oldNote.createdAt,
    );
    noteBook.update(updated);
  }

  void _validate(String title, String text) {
    if (title.trim().isEmpty && text.trim().isEmpty) {
      throw NoteException('Please write something.');
    }
    if (title.trim().isEmpty) {
      throw NoteException('Title cannot be empty');
    }
    if (title.length > 50) {
      throw NoteException('Title is too long (max 50 characters)');
    }
  }

  void _checkDuplicate(
    List<Note> notes,
    String title,
    String text, {
    String? excludeId,
  }) {
    final duplicate = checker.findDuplicate(
      notes,
      title,
      text,
      excludeId: excludeId,
    );

    if (duplicate != null) {
      throw DuplicateNoteException(duplicate);
    }
  }
}
