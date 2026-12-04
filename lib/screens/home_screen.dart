import 'package:flutter/material.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/models/note_book.dart';
import 'package:notepyrite/service/note_service.dart';
import 'package:notepyrite/service/streak_calculator.dart';
import 'package:notepyrite/widgets/home/note_card.dart';
import 'package:notepyrite/widgets/shared/app_button.dart';
import 'package:notepyrite/widgets/shared/app_text_field.dart';
import 'package:notepyrite/widgets/shared/delete_note_dialog.dart';
import 'package:notepyrite/widgets/shared/streak_card.dart';
import 'package:notepyrite/screens/note_editor_screen.dart';
import 'package:notepyrite/screens/writing_habit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final NoteBook _noteBook = NoteBook();
  late final NoteService _noteService;
  final StreakCalculator _streakCalculator = StreakCalculator();
  final TextEditingController _searchController = TextEditingController();

  String _query = '';

  @override
  void initState() {
    super.initState();
    _noteService = NoteService(_noteBook);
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

  Future<void> _openCreate() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteEditorScreen(noteService: _noteService),
      ),
    );
    if (changed == true) {
      setState(_refreshStreak);
    }
  }

  Future<void> _openEdit(Note note) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteEditorScreen(
          noteService: _noteService,
          noteId: note.id,
          initialTitle: note.title,
          initialText: note.text,
        ),
      ),
    );
    if (changed == true) {
      setState(_refreshStreak);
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
    setState(_refreshStreak);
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
        onPressed: _openCreate,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            StreakCard(
              currentStreak: _noteBook.streak.cur,
              bestStreak: _noteBook.streak.best,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _searchController,
              label: 'Search',
              hint: 'Search notes by title or text',
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 12),
            if (_query.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: 'Clear search',
                  filled: false,
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
              ),
            const SizedBox(height: 12),
            Expanded(
              child: notes.isEmpty
                  ? Center(
                      child: Text(
                        _query.isEmpty ? 'No notes yet.' : 'No notes found',
                      ),
                    )
                  : ListView.builder(
                      itemCount: notes.length,
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        return NoteCard(
                          note: note,
                          onEdit: () => _openEdit(note),
                          onDelete: () => _deleteNote(note),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
