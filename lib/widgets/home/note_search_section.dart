import 'package:flutter/material.dart';

import 'package:notepyrite/widgets/shared/app_button.dart';
import 'package:notepyrite/widgets/shared/app_text_field.dart';

class NoteSearchSection extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const NoteSearchSection({
    super.key,
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          controller: controller,
          label: 'Search',
          hint: 'Search notes by title or text',
          onChanged: onChanged,
        ),
        if (query.isNotEmpty) ...[
          const SizedBox(height: 8),
          AppButton(label: 'Clear search', filled: false, onPressed: onClear),
        ],
      ],
    );
  }
}
