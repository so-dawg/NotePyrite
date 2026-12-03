import 'package:notepyrite/models/note.dart';

class NoteException implements Exception {
  final String message;

  NoteException(this.message);

  @override
  String toString() => 'NoteException: $message';
}

class DuplicateNoteException extends NoteException {
  final Note conflictingNote;

  DuplicateNoteException(this.conflictingNote)
    : super('This note already exists.');
}
