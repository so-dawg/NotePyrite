import 'package:flutter/material.dart';

import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/widgets/habit/reminder_time_tile.dart';
import 'package:notepyrite/widgets/habit/reminder_toggle_tile.dart';
import 'package:notepyrite/widgets/shared/section_header.dart';
import 'package:notepyrite/widgets/shared/streak_card.dart';

class WritingHabitScreen extends StatefulWidget {
  final NoteBook notebook;

  const WritingHabitScreen({super.key, required this.notebook});

  @override
  State<WritingHabitScreen> createState() => _WritingHabitScreenState();
}

class _WritingHabitScreenState extends State<WritingHabitScreen> {
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: widget.notebook.reminder.hour,
        minute: widget.notebook.reminder.minute,
      ),
    );
    if (picked != null) {
      setState(() {
        widget.notebook.reminder.hour = picked.hour;
        widget.notebook.reminder.minute = picked.minute;
      });
    }
  }

  String _formatTime() {
    final hour = widget.notebook.reminder.hour.toString().padLeft(2, '0');
    final minute = widget.notebook.reminder.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final reminder = widget.notebook.reminder;

    return Scaffold(
      appBar: AppBar(title: const Text('Writing habits')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              title: 'Your streak',
              subtitle: 'A day counts when you save a note with 5+ words.',
            ),
            const SizedBox(height: 12),
            StreakCard(
              currentStreak: widget.notebook.streak.cur,
              bestStreak: widget.notebook.streak.best,
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Reminder',
              subtitle: 'Default reminder time is 20:00.',
            ),
            const SizedBox(height: 8),
            ReminderToggleTile(
              value: reminder.isOn,
              onChanged: (value) => setState(() => reminder.isOn = value),
            ),
            ReminderTimeTile(timeLabel: _formatTime(), onChange: _pickTime),
          ],
        ),
      ),
    );
  }
}
