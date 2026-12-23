import 'package:flutter/material.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/screens/note_editor_screen.dart';
import 'package:notepyrite/screens/writing_habit_screen.dart';
import 'package:notepyrite/service/note_service.dart';
import 'package:notepyrite/service/reminder_service.dart';
import 'package:notepyrite/service/streak_calculator.dart';
import 'package:notepyrite/widgets/home/note_list_section.dart';
import 'package:notepyrite/widgets/home/note_search_section.dart';
import 'package:notepyrite/widgets/shared/delete_note_dialog.dart';
import 'package:notepyrite/widgets/shared/reminder_banner.dart';
import 'package:notepyrite/widgets/shared/streak_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    _noteService = NoteService(_noteBook);
    _reminderService = ReminderService(_noteBook);
    _refreshStreak();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refreshStreak() {
    _streakCalculator.update(_noteBook.streak, _noteBook.notes, DateTime.now());
  }

  List<Note> get _visibleNotes => _noteService.searchNotes(_query);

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
      setState(() {
        _refreshStreak();
      });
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

  @override
  Widget build(BuildContext context) {
    final notes = _visibleNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NotePyrite'),
        actions: [
          IconButton(
            onPressed: _openHabits,
            icon: const Icon(Icons.access_time),
            tooltip: 'Writing habits',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        tooltip: 'New note',
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_showReminder) ...[
              ReminderBanner(
                message: _reminderService.reminderMessage(),
                onWriteNow: () => _openEditor(),
                onDismiss: () => setState(() => _reminderDismissed = true),
              ),
              const SizedBox(height: 12),
            ],
            StreakCard(
              currentStreak: _noteBook.streak.cur,
              bestStreak: _noteBook.streak.best,
            ),
            const SizedBox(height: 12),
            NoteSearchSection(
              controller: _searchController,
              query: _query,
              onChanged: (value) => setState(() => _query = value),
              onClear: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: NoteListSection(
                notes: notes,
                isSearching: _query.trim().isNotEmpty,
                onEdit: (note) => _openEditor(
                  noteId: note.id,
                  initialTitle: note.title,
                  initialText: note.text,
                ),
                onDelete: _deleteNote,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
