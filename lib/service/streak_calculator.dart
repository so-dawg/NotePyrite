import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/writing_streak.dart';

class StreakCalculator {
  bool hasCountedOn(List<Note> notes, DateTime day) {
    for (Note note in notes) {
      if (note.countsForStreak && _isSameDay(note.createdAt, day)) {
        return true;
      }
    }
    return false;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  void update(WritingStreak streak, List<Note> notes, DateTime today) {
    DateTime day = today;
    if (!hasCountedOn(notes, day)) {
      day = day.subtract(const Duration(days: 1));
    }

    int count = 0;
    while (hasCountedOn(notes, day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }

    streak.cur = count;

    if (count > streak.best) {
      streak.best = count;
    }
  }
}
