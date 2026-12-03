import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';

class ReminderService {
  final NoteBook notebook;

  ReminderService(this.notebook);

  bool shouldShowReminder(DateTime now) {
    if (!notebook.reminder.isOn) {
      return false;
    }

    int nowMinutes = now.hour * 60 + now.minute;
    int reminderMinutes =
        notebook.reminder.hour * 60 + notebook.reminder.minute;
    bool timeIsRight = nowMinutes >= reminderMinutes;

    bool alreadyWrote = false;
    for (Note note in notebook.notes) {
      if (note.countsForStreak && _isSameDay(note.createdAt, now)) {
        alreadyWrote = true;
      }
    }

    return timeIsRight && !alreadyWrote;
  }

  String reminderMessage() {
    if (notebook.streak.cur > 0) {
      return 'Keep your ${notebook.streak.cur}-day streak! Write a note today.';
    }
    return 'Time for a little writing. Capture a thought before the day ends.';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
