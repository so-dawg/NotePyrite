import 'package:flutter/material.dart';

import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/widgets/shared/app_button.dart';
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
            StreakCard(
              currentStreak: widget.notebook.streak.cur,
              bestStreak: widget.notebook.streak.best,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Daily reminder'),
              value: reminder.isOn,
              onChanged: (value) => setState(() => reminder.isOn = value),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Reminder time'),
              subtitle: Text(_formatTime()),
              trailing: AppButton(
                label: 'Change',
                onPressed: _pickTime,
                filled: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
