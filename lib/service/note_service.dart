import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/service/duplicate_checker.dart';
import 'package:notepyrite/service/note_exception.dart';

class NoteService {
  final NoteBook noteBook;
  final DuplicateChecker checker = DuplicateChecker();

  NoteService(this.noteBook);

  void createNote(String title, String text) {
    if (title.trim().isEmpty) {
      throw NoteException('Title cannot be empty');
    }

    if (title.length > 50) {
      throw NoteException('Title is too long');
    }

    if (checker.check(noteBook.notes, title, text)) {
      throw NoteException('This note already exists');
    }

    noteBook.notes.add(Note(title: title, text: text));
  }
}
