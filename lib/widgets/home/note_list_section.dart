import 'package:flutter/material.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/widgets/home/note_card.dart';

class NoteListSection extends StatelessWidget {
  final List<Note> notes;
  final bool isSearching;
  final ValueChanged<Note> onEdit;
  final ValueChanged<Note> onDelete;

  const NoteListSection({
    super.key,
    required this.notes,
    required this.isSearching,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return Center(
        child: Text(isSearching ? 'No notes found' : 'No notes yet.'),
      );
    }

    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return NoteCard(
          note: note,
          onEdit: () => onEdit(note),
          onDelete: () => onDelete(note),
        );
      },
    );
  }
}
