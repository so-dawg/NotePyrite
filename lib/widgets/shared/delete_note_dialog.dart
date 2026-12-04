import 'package:flutter/material.dart';

import 'package:notepyrite/widgets/shared/app_button.dart';

class DeleteNoteDialog extends StatelessWidget {
  final String noteTitle;

  const DeleteNoteDialog({super.key, required this.noteTitle});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete note?'),
      content: Text('Are you sure you want to delete "$noteTitle"?'),
      actions: [
        AppButton(
          label: 'Cancel',
          onPressed: () => Navigator.of(context).pop(false),
          filled: false,
        ),
        AppButton(
          label: 'Delete',
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
