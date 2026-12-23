import 'package:flutter/material.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/widgets/shared/app_button.dart';

class DuplicateNoteDialog extends StatelessWidget {
  final Note existingNote;

  const DuplicateNoteDialog({super.key, required this.existingNote});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Duplicate note'),
      content: Text(
        'This note already exists.\n\nExisting note: "${existingNote.title}"',
      ),
      actions: [
        AppButton(
          label: 'Cancel',
          filled: false,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: 'Open existing note',
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
