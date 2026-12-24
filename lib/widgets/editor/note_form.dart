import 'package:flutter/material.dart';

import 'package:notepyrite/widgets/editor/word_count_label.dart';
import 'package:notepyrite/widgets/shared/app_text_field.dart';

class NoteForm extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController textController;

  const NoteForm({
    super.key,
    required this.titleController,
    required this.textController,
  });

  int _countWords(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return 0;
    return clean.split(RegExp(r'\s+')).length;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextField(
          controller: titleController,
          label: 'Title',
          hint: 'Note title',
        ),
        const SizedBox(height: 10),
        // Roomier padding and larger text make the note body easier to type in.
        Expanded(
          child: AppTextField(
            controller: textController,
            label: 'Text',
            hint: 'Write your note...',
            maxLines: null,
            fontSize: 18,
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: textController,
            builder: (context, value, _) {
              return WordCountLabel(count: _countWords(value.text));
            },
          ),
        ),
      ],
    );
  }
}
