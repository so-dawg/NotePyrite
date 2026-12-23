import 'package:flutter/material.dart';

import 'package:notepyrite/widgets/shared/app_button.dart';

class UnsavedChangesDialog extends StatelessWidget {
  const UnsavedChangesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save changes?'),
      content: const Text('You have unsaved changes.'),
      actions: [
        AppButton(
          label: 'Cancel',
          filled: false,
          onPressed: () => Navigator.of(context).pop('cancel'),
        ),
        AppButton(
          label: 'Discard',
          filled: false,
          onPressed: () => Navigator.of(context).pop('discard'),
        ),
        AppButton(
          label: 'Save',
          onPressed: () => Navigator.of(context).pop('save'),
        ),
      ],
    );
  }
}
