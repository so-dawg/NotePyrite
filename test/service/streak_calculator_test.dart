import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/writing_streak.dart';
import 'package:notepyrite/service/streak_calculator.dart';

Note noteOn(DateTime day, {String text = 'one two three four five'}) {
  return Note(title: 't', text: text, createdAt: day);
}

void main() {
  group('StreakCalculator', () {
    final calculator = StreakCalculator();

    test('counts consecutive days including today', () {
      final streak = WritingStreak();
      final notes = [
        noteOn(DateTime(2026, 12, 18)),
        noteOn(DateTime(2026, 12, 17)),
      ];

      calculator.update(streak, notes, DateTime(2026, 12, 18, 20));

      expect(streak.cur, 2);
      expect(streak.best, 2);
    });

    test('keeps streak when today has no note yet but yesterday did', () {
      final streak = WritingStreak();
      final notes = [noteOn(DateTime(2026, 12, 17))];

      calculator.update(streak, notes, DateTime(2026, 12, 18, 9));

      expect(streak.cur, 1);
    });

    test('resets to zero after a full missed day', () {
      final streak = WritingStreak(cur: 3, best: 3);
      final notes = [noteOn(DateTime(2026, 12, 16))];

      calculator.update(streak, notes, DateTime(2026, 12, 18, 9));

      expect(streak.cur, 0);
      expect(streak.best, 3);
    });

    test('second note on same day does not increase streak', () {
      final streak = WritingStreak();
      final notes = [
        noteOn(DateTime(2026, 12, 18, 8)),
        noteOn(DateTime(2026, 12, 18, 20)),
      ];

      calculator.update(streak, notes, DateTime(2026, 12, 18, 21));

      expect(streak.cur, 1);
    });

    test('deleting today only counting note recalculates streak', () {
      final streak = WritingStreak();
      final notes = [
        noteOn(DateTime(2026, 12, 17)),
        noteOn(DateTime(2026, 12, 18)),
      ];
      calculator.update(streak, notes, DateTime(2026, 12, 18, 21));
      expect(streak.cur, 2);

      notes.removeWhere((n) => n.createdAt.day == 18);
      calculator.update(streak, notes, DateTime(2026, 12, 18, 21));

      expect(streak.cur, 1);
    });

    test('notes under 5 words do not count', () {
      final streak = WritingStreak();
      final notes = [
        noteOn(DateTime(2026, 12, 18), text: 'one two three four'),
      ];

      calculator.update(streak, notes, DateTime(2026, 12, 18, 21));

      expect(streak.cur, 0);
    });
  });
}
