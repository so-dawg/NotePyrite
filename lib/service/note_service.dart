import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/service/duplicate_checker.dart';
import 'package:notepyrite/service/note_exception.dart';

class NoteService {
  final NoteBook noteBook;
  final DuplicateChecker checker = DuplicateChecker();

  NoteService(this.noteBook);

  void createNote(
    String title,
    String text, {
    bool isPinned = false,
    List<String> tags = const [],
    List<String> imagePaths = const [],
    String checklistHeading = '',
    List<ChecklistItem> checklist = const [],
    String closingLine = '',
  }) {
    _validate(title, text);

    _checkDuplicate(noteBook.notes, title, text);

    noteBook.notes.add(
      Note(
        title: title,
        text: text,
        isPinned: isPinned,
        tags: tags,
        imagePaths: imagePaths,
        checklistHeading: checklistHeading,
        checklist: checklist,
        closingLine: closingLine,
      ),
    );
  }

  void editNote(
    String id,
    String title,
    String text, {
    bool? isPinned,
    List<String>? tags,
    List<String>? imagePaths,
    String? checklistHeading,
    List<ChecklistItem>? checklist,
    String? closingLine,
  }) {
    final oldNote = noteBook.findById(id);
    if (oldNote == null) {
      throw NoteException('Note not found');
    }

    _validate(title, text);

    _checkDuplicate(noteBook.notes, title, text, excludeId: id);

    noteBook.update(
      _copy(
        oldNote,
        title: title,
        text: text,
        isPinned: isPinned,
        tags: tags,
        imagePaths: imagePaths,
        checklistHeading: checklistHeading,
        checklist: checklist,
        closingLine: closingLine,
      ),
    );
  }

  // Pin or unpin a note; the home screen shows pinned notes first.
  void togglePin(String id) {
    final note = noteBook.findById(id);
    if (note == null) return;
    noteBook.update(_copy(note, isPinned: !note.isPinned));
  }

  bool deleteNote(String id) {
    final before = noteBook.notes.length;
    noteBook.remove(id);
    return noteBook.notes.length < before;
  }

  List<Note> searchNotes(String query) {
    final clean = query.trim();
    if (clean.isEmpty) return List<Note>.from(noteBook.notes);

    final lower = clean.toLowerCase();
    return noteBook.notes.where((note) {
      return note.title.toLowerCase().contains(lower) ||
          note.text.toLowerCase().contains(lower) ||
          note.checklistHeading.toLowerCase().contains(lower) ||
          note.checklist.any(
            (item) => item.label.toLowerCase().contains(lower),
          ) ||
          note.tags.any((tag) => tag.toLowerCase().contains(lower));
    }).toList();
  }

  // Notes are immutable, so updating makes a copy with the new values.
  Note _copy(
    Note note, {
    String? title,
    String? text,
    bool? isPinned,
    List<String>? tags,
    List<String>? imagePaths,
    String? checklistHeading,
    List<ChecklistItem>? checklist,
    String? closingLine,
  }) {
    return Note(
      id: note.id,
      title: title ?? note.title,
      text: text ?? note.text,
      createdAt: note.createdAt,
      isPinned: isPinned ?? note.isPinned,
      tags: tags ?? note.tags,
      imagePaths: imagePaths ?? note.imagePaths,
      checklistHeading: checklistHeading ?? note.checklistHeading,
      checklist: checklist ?? note.checklist,
      closingLine: closingLine ?? note.closingLine,
    );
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
