import 'package:flutter/material.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/screens/note_editor_screen.dart';
import 'package:notepyrite/screens/writing_habit_screen.dart';
import 'package:notepyrite/service/note_service.dart';
import 'package:notepyrite/service/reminder_service.dart';
import 'package:notepyrite/service/streak_calculator.dart';
import 'package:notepyrite/theme/app_colors.dart';
import 'package:notepyrite/widgets/shared/delete_note_dialog.dart';
import 'package:notepyrite/widgets/shared/reminder_banner.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  // The existing app logic: an in-memory notebook and its services.
  final NoteBook _noteBook = NoteBook();
  late final NoteService _noteService;
  late final ReminderService _reminderService;
  final StreakCalculator _streakCalculator = StreakCalculator();
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  bool _reminderDismissed = false;

  @override
  void initState() {
    super.initState();
    _seedSampleNotes();
    _noteService = NoteService(_noteBook);
    _reminderService = ReminderService(_noteBook);
    _refreshStreak();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Sample notes make the screen useful on first launch. Dates are relative
  // to today so the real streak calculator sees a 3-day streak.
  void _seedSampleNotes() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _noteBook.add(
      Note(
        title: 'Small things, good days',
        // Full sample note opened by the Edit note screen.
        text:
            'I want to make more room for the little things that make an '
            'ordinary day feel good.\n\n'
            'More slow mornings. More walks without a destination. More '
            'making time to make.',
        checklistHeading: 'A few things to come back to',
        checklist: const [
          ChecklistItem(
            label: 'Leave my phone behind on a walk',
            isChecked: true,
          ),
          ChecklistItem(label: 'Write a page, just for me'),
          ChecklistItem(label: 'Make something with my hands'),
        ],
        closingLine: 'Less rushing. More noticing.',
        createdAt: DateTime(today.year, today.month, today.day, 9, 30),
      ),
    );
    _noteBook.add(
      Note(
        title: 'A few ideas for the weekend',
        text: 'Farmers market, a new recipe, and no alarms.',
        createdAt: DateTime(today.year, today.month, today.day - 1, 18, 15),
      ),
    );
    _noteBook.add(
      Note(
        title: 'The next chapter',
        text: 'Notes from our latest brainstorm.',
        createdAt: DateTime(today.year, today.month, today.day - 2, 10, 0),
      ),
    );
    _noteBook.add(
      Note(
        title: 'Books to get lost in',
        text: 'The Creative Act · A Field Guide to Getting Lost',
        createdAt: DateTime(today.year, today.month, today.day - 5, 20, 10),
      ),
    );
    _noteBook.streak.best = 7;
  }

  void _refreshStreak() {
    _streakCalculator.update(_noteBook.streak, _noteBook.notes, DateTime.now());
  }

  // Pinned notes always appear at the top; other notes keep their order.
  List<Note> get _visibleNotes {
    final notes = _noteService.searchNotes(_query);
    final pinned = notes.where((note) => note.isPinned).toList();
    final others = notes.where((note) => !note.isPinned).toList();
    return [...pinned, ...others];
  }

  bool get _showReminder {
    return !_reminderDismissed &&
        _reminderService.shouldShowReminder(DateTime.now());
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openEditor({
    String? noteId,
    String initialTitle = '',
    String initialText = '',
  }) async {
    final result = await Navigator.of(context).push<NoteEditorResult>(
      MaterialPageRoute(
        builder: (_) => NoteEditorScreen(
          noteService: _noteService,
          noteId: noteId,
          initialTitle: initialTitle,
          initialText: initialText,
        ),
      ),
    );

    if (!mounted || result == null) return;

    if (result.openExisting != null) {
      final note = result.openExisting!;
      await _openEditor(
        noteId: note.id,
        initialTitle: note.title,
        initialText: note.text,
      );
      return;
    }

    if (result.deleted) {
      setState(_refreshStreak);
      return;
    }

    if (result.saved) {
      setState(() {
        _reminderDismissed = false;
        _refreshStreak();
      });
      if (result.shortNote) {
        _showMessage('Write at least 5 words to count for today.');
      }
    }
  }

  Future<void> _deleteNote(Note note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DeleteNoteDialog(noteTitle: note.title),
    );
    if (confirmed == true) {
      _noteService.deleteNote(note.id);
      setState(_refreshStreak);
    }
  }

  Future<void> _openHabits() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => WritingHabitScreen(notebook: _noteBook),
      ),
    );
    if (mounted) {
      setState(_refreshStreak);
    }
  }

  // --- Date and text helpers -----------------------------------------------
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDate(DateTime createdAt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(createdAt.year, createdAt.month, createdAt.day);
    final diff = today.difference(day).inDays;

    final String dateLabel;
    if (diff == 0) {
      dateLabel = 'Today';
    } else if (diff == 1) {
      dateLabel = 'Yesterday';
    } else {
      dateLabel = '${_months[createdAt.month - 1]} ${createdAt.day}';
    }
    return '$dateLabel · ${_formatTime(createdAt)}';
  }

  String _formatTime(DateTime dateTime) {
    final hour24 = dateTime.hour;
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final period = hour24 < 12 ? 'AM' : 'PM';
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  String _preview(Note note) {
    // Show the first non-empty line as the one-line preview.
    for (final line in note.text.split('\n')) {
      final clean = line
          .trim()
          .replaceAll('**', '')
          .replaceAll('==', '')
          .replaceFirst(RegExp(r'^## '), '')
          .replaceFirst(RegExp(r'^- '), '')
          .replaceFirst(RegExp(r'^\d+\. '), '')
          .trim();
      if (clean.isNotEmpty) return clean;
    }
    return 'No preview';
  }

  @override
  Widget build(BuildContext context) {
    final notes = _visibleNotes;

    return Scaffold(
      backgroundColor: kBackground,
      // SafeArea keeps everything below the phone's status bar and notch.
      body: SafeArea(
        // Scrolling lets the layout fit small and large phone screens.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The existing reminder only appears when it is due.
              if (_showReminder) ...[
                ReminderBanner(
                  message: _reminderService.reminderMessage(),
                  onWriteNow: () => _openEditor(),
                  onDismiss: () => setState(() => _reminderDismissed = true),
                ),
                const SizedBox(height: 16),
              ],
              _buildHeader(),
              const SizedBox(height: 28),
              _buildStreakCard(),
              const SizedBox(height: 20),
              _buildSearchBar(),
              const SizedBox(height: 28),
              _buildNotesHeader(notes.length),
              const SizedBox(height: 8),
              _buildNoteList(notes),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // 1. Header: title, subtitle, and the square "+" button.
  Widget _buildHeader() {
    return Row(
      children: [
        // Expanded lets the text wrap instead of pushing the button off-screen.
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NotePyrite',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: kText,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Your thoughts, one day at a time.',
                style: TextStyle(fontSize: 14, color: kMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: () => _openEditor(),
          style: ElevatedButton.styleFrom(
            backgroundColor: kPurple,
            foregroundColor: Colors.white,
            minimumSize: const Size(48, 48),
            maximumSize: const Size(48, 48),
            padding: EdgeInsets.zero,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Icon(Icons.add, size: 26),
        ),
      ],
    );
  }

  // 2. Streak card: live streak on the left, personal best on the right.
  Widget _buildStreakCard() {
    final streak = _noteBook.streak.cur;
    final best = _noteBook.streak.best;
    final wroteToday = _streakCalculator.hasCountedOn(
      _noteBook.notes,
      DateTime.now(),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kLightPurple,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  streak > 0
                      ? '$streak-day writing streak'
                      : 'Start a writing streak',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: kText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  wroteToday
                      ? "Today's writing is complete"
                      : 'Write a note today to keep it going',
                  style: const TextStyle(fontSize: 13, color: kMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$best days',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: kPurple,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Personal best',
                style: TextStyle(fontSize: 12, color: kMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 3. Search bar: typing filters the list using NoteService.searchNotes.
  Widget _buildSearchBar() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kDivider),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 22, color: kMuted),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              cursorColor: kPurple,
              style: const TextStyle(fontSize: 15, color: kText),
              decoration: const InputDecoration(
                hintText: 'Search notes',
                hintStyle: TextStyle(fontSize: 15, color: kMuted),
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
              ),
            ),
          ),
          if (_query.isNotEmpty) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.close, size: 18, color: kMuted),
              tooltip: 'Clear search',
              onPressed: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
          ],
        ],
      ),
    );
  }

  // 4. Section title and the live number of visible notes.
  Widget _buildNotesHeader(int count) {
    return Row(
      children: [
        const Text(
          'All notes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: kText,
          ),
        ),
        const Spacer(),
        Text(
          '$count ${count == 1 ? 'note' : 'notes'}',
          style: const TextStyle(fontSize: 13, color: kMuted),
        ),
      ],
    );
  }

  // 5. Note list with thin dividers and the first note highlighted.
  Widget _buildNoteList(List<Note> notes) {
    if (notes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            _query.trim().isEmpty ? 'No notes yet.' : 'No notes found',
            style: const TextStyle(fontSize: 14, color: kMuted),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < notes.length; i++) ...[
          if (i > 0)
            const Divider(
              height: 1,
              thickness: 1,
              color: kDivider,
              indent: 14,
              endIndent: 14,
            ),
          _buildNoteRow(notes[i], isHighlighted: i == 0),
        ],
      ],
    );
  }

  Widget _buildNoteRow(Note note, {required bool isHighlighted}) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      // Tap to edit, long-press to delete.
      child: InkWell(
        onTap: () => _openEditor(
          noteId: note.id,
          initialTitle: note.title,
          initialText: note.text,
        ),
        onLongPress: () => _deleteNote(note),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: isHighlighted
              ? BoxDecoration(
                  color: kLightPurple,
                  borderRadius: BorderRadius.circular(16),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: kText,
                      ),
                    ),
                  ),
                  if (note.isPinned) ...[
                    const SizedBox(width: 8),
                    const Icon(Icons.push_pin, size: 15, color: kPurple),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              // maxLines + ellipsis keeps each preview to a single line.
              Text(
                _preview(note),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13.5, color: kMuted),
              ),
              if (note.tags.isNotEmpty || note.imagePaths.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (note.imagePaths.isNotEmpty)
                      const Icon(Icons.image_outlined, size: 15, color: kMuted),
                    for (final tag in note.tags)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: kLightPurple,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(fontSize: 11, color: kPurple),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Text(
                _formatDate(note.createdAt),
                style: const TextStyle(fontSize: 12, color: kMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 6. Bottom navigation bar: Notes is selected, Writing habit opens habits.
  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: kDivider)),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Equal widths on all phones.
        backgroundColor: Colors.transparent,
        elevation: 0,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) _openHabits();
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
