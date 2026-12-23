import 'package:flutter/material.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/service/note_exception.dart';
import 'package:notepyrite/service/note_service.dart';
import 'package:notepyrite/widgets/editor/note_form.dart';
import 'package:notepyrite/widgets/shared/app_button.dart';
import 'package:notepyrite/widgets/shared/duplicate_note_dialog.dart';
import 'package:notepyrite/widgets/shared/unsaved_changes_dialog.dart';

class NoteEditorResult {
  final bool saved;
  final bool shortNote;
  final Note? openExisting;

  const NoteEditorResult({
    this.saved = false,
    this.shortNote = false,
    this.openExisting,
  });
}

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

  bool get _hasChanges {
    return _titleController.text != widget.initialTitle ||
        _textController.text != widget.initialText;
  }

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

  Future<void> _handleBack() async {
    if (!_hasChanges) {
      Navigator.of(context).pop(const NoteEditorResult());
      return;
    }

    final action = await showDialog<String>(
      context: context,
      builder: (_) => const UnsavedChangesDialog(),
    );

    if (!mounted || action == null || action == 'cancel') return;

    if (action == 'discard') {
      Navigator.of(context).pop(const NoteEditorResult());
      return;
    }

    if (action == 'save') {
      await _save();
    }
  }

  Future<void> _save() async {
    final title = _titleController.text;
    final text = _textController.text;

    try {
      if (_isEditing) {
        widget.noteService.editNote(widget.noteId!, title, text);
      } else {
        widget.noteService.createNote(title, text);
      }

      final wordCount = text.trim().isEmpty
          ? 0
          : text.trim().split(RegExp(r'\s+')).length;
      if (!mounted) return;
      Navigator.of(context)
          .pop(NoteEditorResult(saved: true, shortNote: wordCount < 5));
    } on DuplicateNoteException catch (e) {
      final openExisting = await showDialog<bool>(
        context: context,
        builder: (_) => DuplicateNoteDialog(existingNote: e.conflictingNote),
      );
      if (!mounted) return;
      if (openExisting == true) {
        Navigator.of(context)
            .pop(NoteEditorResult(openExisting: e.conflictingNote));
      } else {
        setState(() => _errorMessage = e.message);
      }
    } on NoteException catch (e) {
      setState(() => _errorMessage = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit note' : 'New note'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBack,
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: NoteForm(
                  titleController: _titleController,
                  textController: _textController,
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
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
                    onPressed: _handleBack,
                  ),
                  const SizedBox(width: 8),
                  AppButton(label: 'Save', onPressed: _save),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
