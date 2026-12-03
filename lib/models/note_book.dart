import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/reminder.dart';
import 'package:notepyrite/models/writing_streak.dart';

class NoteBook {
  final List<Note> notes = [];
  final WritingStreak streak = WritingStreak();
  final Reminder reminder;

  NoteBook({Reminder? reminder}) : reminder = reminder ?? Reminder();

  void add(Note note) {
    notes.add(note);
  }

  bool update(Note updated) {
    for (int i = 0; i < notes.length; i++) {
      if (notes[i].id == updated.id) {
        notes[i] = updated;
        return true;
      }
    }
    return false;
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
