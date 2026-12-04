import 'package:flutter/material.dart';

import 'package:notepyrite/service/note_exception.dart';
import 'package:notepyrite/service/note_service.dart';
import 'package:notepyrite/widgets/shared/app_button.dart';
import 'package:notepyrite/widgets/shared/app_text_field.dart';

class NoteEditorScreen extends StatefulWidget {
  final NoteService noteService;
  final String? noteId;
  final String initialTitle;
  final String initialText;

  const NoteEditorScreen({
    super.key,
    required this.noteService,
    this.noteId,
    this.initialTitle = '',
    this.initialText = '',
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _textController;
  String? _errorMessage;

  bool get _isEditing => widget.noteId != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _textController = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text;
    final text = _textController.text;

    try {
      if (_isEditing) {
        widget.noteService.editNote(widget.noteId!, title, text);
      } else {
        widget.noteService.createNote(title, text);
      }
      Navigator.of(context).pop(true);
    } on NoteException catch (e) {
      setState(() => _errorMessage = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit note' : 'New note')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppTextField(
              controller: _titleController,
              label: 'Title',
              hint: 'Note title',
            ),
            const SizedBox(height: 12),
            Expanded(
              child: AppTextField(
                controller: _textController,
                label: 'Text',
                hint: 'Write your note...',
                maxLines: null,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: 'Cancel',
                  filled: false,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                const SizedBox(width: 8),
                AppButton(label: 'Save', onPressed: _save),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
