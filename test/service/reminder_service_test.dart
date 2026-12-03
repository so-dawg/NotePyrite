import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/service/reminder_service.dart';

void main() {
  group('ReminderService', () {
    test('defaults to 8 PM', () {
      final book = NoteBook();

      expect(book.reminder.hour, 20);
      expect(book.reminder.minute, 0);
      expect(book.reminder.isOn, isTrue);
    });

    test('does not show when the reminder is off', () {
      final book = NoteBook();
      book.reminder.isOn = false;
      final service = ReminderService(book);

      expect(service.shouldShowReminder(DateTime(2026, 12, 4, 21, 0)), isFalse);
    });

    test('does not show before the reminder time', () {
      final book = NoteBook();
      final service = ReminderService(book);

      expect(
        service.shouldShowReminder(DateTime(2026, 12, 4, 19, 59)),
        isFalse,
      );
    });

    test('shows at and after the reminder time', () {
      final book = NoteBook();
      final service = ReminderService(book);

      expect(service.shouldShowReminder(DateTime(2026, 12, 4, 20, 0)), isTrue);
      expect(service.shouldShowReminder(DateTime(2026, 12, 4, 21, 30)), isTrue);
    });

    test('uses an edited reminder time', () {
      final book = NoteBook();
      final service = ReminderService(book);

      book.reminder.hour = 9;
      book.reminder.minute = 30;

      expect(service.shouldShowReminder(DateTime(2026, 12, 4, 9, 29)), isFalse);
      expect(service.shouldShowReminder(DateTime(2026, 12, 4, 9, 30)), isTrue);
    });

    test('a qualifying note today suppresses the reminder', () {
      final book = NoteBook();
      book.notes.add(
        Note(
          title: 'Title',
          text: 'one two three four five',
          createdAt: DateTime(2026, 12, 4, 10),
        ),
      );
      final service = ReminderService(book);

      expect(service.shouldShowReminder(DateTime(2026, 12, 4, 20, 0)), isFalse);
    });

    test('a note under five words does not suppress the reminder', () {
      final book = NoteBook();
      book.notes.add(
        Note(
          title: 'Title',
          text: 'one two three four',
          createdAt: DateTime(2026, 12, 4, 10),
        ),
      );
      final service = ReminderService(book);

      expect(service.shouldShowReminder(DateTime(2026, 12, 4, 20, 0)), isTrue);
    });

    test('mentions the current streak in the message', () {
      final book = NoteBook();
      book.streak.cur = 4;
      final service = ReminderService(book);

      expect(
        service.reminderMessage(),
        'Keep your 4-day streak! Write a note today.',
      );
    });

    test('uses the default message without a streak', () {
      final book = NoteBook();
      final service = ReminderService(book);

      expect(
        service.reminderMessage(),
        'Time for a little writing. Capture a thought before the day ends.',
      );
    });
  });
}
