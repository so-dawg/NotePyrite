import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/reminder.dart';
import 'package:notepyrite/models/writing_streak.dart';

class NoteBook {
  final List<Note> notes = [];
  final WritingStreak streak = WritingStreak();
  final Reminder reminder;

  NoteBook({required this.reminder});

  void add(Note note) {
    notes.add(note);
  }

  void remove(String id) {
    notes.removeWhere((note) => note.id == id);
  }

  Note? findById(String id) {
    for (final note in notes) {
      if (note.id == id) return note;
    }
    return null;
  }
}
