import 'package:flutter/material.dart';

// Sample data for the Writing habit screen.
// Kept in one file so it's easy to find and change.
class HabitData {
  static const String title = 'Writing habit';
  static const String subtitle = 'A small moment, just for you.';

  static const int currentStreak = 3;
  static const int bestStreak = 7;

  // Week days shown in the streak card (Monday first).
  static const List<String> weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  // Which days are completed (Tue, Wed, Thu in the sample).
  static const List<bool> completedDays = [
    false,
    true,
    true,
    true,
    false,
    false,
    false,
  ];

  static const String reminderTitle = 'Daily reminder';
  static const String reminderSubtitle = 'A gentle nudge to write.';
  static const String reminderTimeLabel = 'Remind me at';
  static const String reminderSchedule = 'Every day · Local time';

  static const String previewLabel = 'REMINDER PREVIEW';
  static const String previewAppName = 'NotePyrite';
  static const String previewMessage =
      'Time for a little writing. Capture a thought before the day ends.';

  // Default reminder time: 8:00 PM.
  static const TimeOfDay defaultTime = TimeOfDay(hour: 20, minute: 0);
}
