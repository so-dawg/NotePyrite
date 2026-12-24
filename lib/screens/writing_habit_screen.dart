import 'package:flutter/material.dart';

import 'package:notepyrite/data/habit.dart';
import 'package:notepyrite/service/streak_calculator.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/theme/app_colors.dart';

// The Writing habit screen: streak, reminder settings, and a preview.
class WritingHabitScreen extends StatefulWidget {
  final NoteBook notebook;

  const WritingHabitScreen({super.key, required this.notebook});

  @override
  State<WritingHabitScreen> createState() => _WritingHabitScreenState();
}

class _WritingHabitScreenState extends State<WritingHabitScreen> {
  @override
  void initState() {
    super.initState();
    // Keep streak values up to date from real notes.
    StreakCalculator().update(
      widget.notebook.streak,
      widget.notebook.notes,
      DateTime.now(),
    );
  }

  // Pick a reminder time and show it in the preview.
  Future<void> _pickTime() async {
    final reminder = widget.notebook.reminder;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: reminder.hour, minute: reminder.minute),
    );
    if (picked != null) {
      setState(() {
        reminder.hour = picked.hour;
        reminder.minute = picked.minute;
      });
    }
  }

  // Format time like "8:00 PM".
  String _formatTime(int hour24, int minute) {
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final period = hour24 < 12 ? 'AM' : 'PM';
    final mm = minute.toString().padLeft(2, '0');
    return '$hour12:$mm $period';
  }

  // Check if any note with 5+ words was written on a day.
  bool _wroteOn(DateTime day) {
    return widget.notebook.notes.any(
      (note) =>
          note.countsForStreak &&
          note.createdAt.year == day.year &&
          note.createdAt.month == day.month &&
          note.createdAt.day == day.day,
    );
  }

  // This week's days (Monday to Sunday) and whether each one was completed.
  List<bool> _weekCompleted() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return List<bool>.generate(
      7,
      (i) => _wroteOn(monday.add(Duration(days: i))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reminder = widget.notebook.reminder;
    final current = widget.notebook.streak.cur;
    final best = widget.notebook.streak.best;
    final weekDone = _weekCompleted();

    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Title and subtitle.
              const Text(
                HabitData.title,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: kText,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                HabitData.subtitle,
                style: TextStyle(fontSize: 14, color: kMuted),
              ),
              const SizedBox(height: 28),

              // 2. Streak card with week row.
              _buildStreakCard(current, best, weekDone),
              const SizedBox(height: 28),

              // 3. "Make a little time" heading.
              const Text(
                'Make a little time',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kText,
                ),
              ),
              const SizedBox(height: 14),

              // 4. Reminder settings card.
              _buildReminderCard(reminder.isOn, reminder.hour, reminder.minute),
              const SizedBox(height: 10),

              // 5. Small gray schedule text.
              const Text(
                HabitData.reminderSchedule,
                style: TextStyle(fontSize: 12, color: kMuted),
              ),
              const SizedBox(height: 24),

              // 6. Reminder preview.
              _buildPreviewCard(reminder.hour, reminder.minute),
            ],
          ),
        ),
      ),
      // 7. Bottom navigation (Writing habit selected).
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // Light purple card showing current/best streak and the week circles.
  Widget _buildStreakCard(int current, int best, List<bool> weekDone) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kLightPurple,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _streakNumber('$current days', 'Current streak')),
              Expanded(child: _streakNumber('$best days', 'Personal best')),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int i = 0; i < HabitData.weekDays.length; i++)
                _dayCircle(HabitData.weekDays[i], weekDone[i]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _streakNumber(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: kText,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 13, color: kMuted)),
      ],
    );
  }

  // One day circle: purple with check when completed, empty when not.
  Widget _dayCircle(String label, bool done) {
    return Column(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: done ? kPurple : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(color: done ? kPurple : kDivider, width: 1.5),
          ),
          child: done
              ? const Icon(Icons.check, size: 16, color: Colors.white)
              : null,
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: kMuted)),
      ],
    );
  }

  // Card with the reminder switch and time row.
  Widget _buildReminderCard(bool isOn, int hour, int minute) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kDivider),
      ),
      child: Column(
        children: [
          // Daily reminder row with switch.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        HabitData.reminderTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: kText,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        HabitData.reminderSubtitle,
                        style: TextStyle(fontSize: 13, color: kMuted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isOn,
                  activeThumbColor: Colors.white,
                  activeTrackColor: kPurple,
                  onChanged: (value) {
                    setState(() => widget.notebook.reminder.isOn = value);
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: kDivider),
          // Time row opens the time picker.
          InkWell(
            onTap: _pickTime,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Row(
                children: [
                  const Text(
                    HabitData.reminderTimeLabel,
                    style: TextStyle(fontSize: 15, color: kText),
                  ),
                  const Spacer(),
                  Text(
                    _formatTime(hour, minute),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: kPurple,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right, size: 20, color: kMuted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Preview card that shows the chosen reminder time.
  Widget _buildPreviewCard(int hour, int minute) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            HabitData.previewLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: kMuted,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: kLightPurple,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: kPurple,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  HabitData.previewAppName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: kText,
                  ),
                ),
              ),
              Text(
                _formatTime(hour, minute),
                style: const TextStyle(fontSize: 13, color: kMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            HabitData.previewMessage,
            style: TextStyle(fontSize: 14, height: 1.5, color: kMuted),
          ),
        ],
      ),
    );
  }

  // Bottom navigation: Notes goes back, Writing habit is selected.
  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: kDivider)),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.transparent,
        elevation: 0,
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) Navigator.of(context).pop();
        },
        selectedItemColor: kPurple,
        unselectedItemColor: kMuted,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.notes_rounded),
            label: 'Notes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Writing habit',
          ),
        ],
      ),
    );
  }
}
