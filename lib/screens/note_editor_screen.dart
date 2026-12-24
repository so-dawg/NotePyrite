import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/service/note_exception.dart';
import 'package:notepyrite/service/note_service.dart';
import 'package:notepyrite/theme/app_colors.dart';
import 'package:notepyrite/widgets/editor/text_formatting.dart';
import 'package:notepyrite/widgets/shared/delete_note_dialog.dart';
import 'package:notepyrite/widgets/shared/duplicate_note_dialog.dart';
import 'package:notepyrite/widgets/shared/unsaved_changes_dialog.dart';

// What the editor sends back to the home screen after it closes.
class NoteEditorResult {
  final bool saved;
  final bool deleted;
  final bool shortNote;
  final Note? openExisting;

  const NoteEditorResult({
    this.saved = false,
    this.deleted = false,
    this.shortNote = false,
    this.openExisting,
  });
}

// One checklist row with its own text field and real checked state.
class _CheckItem {
  _CheckItem({required String label, this.isChecked = false})
    : controller = TextEditingController(text: label);

  final TextEditingController controller;
  bool isChecked;

  String get label => controller.text;

  void dispose() => controller.dispose();
}

// A saved copy of the editor state, used by Undo and Redo.
class _Snapshot {
  const _Snapshot({
    required this.title,
    required this.body,
    required this.closing,
    required this.checklistHeading,
    required this.hasChecklist,
    required this.checklist,
    required this.tags,
    required this.imagePaths,
    required this.pinned,
  });

  final String title;
  final String body;
  final String closing;
  final String checklistHeading;
  final bool hasChecklist;
  final List<ChecklistItem> checklist;
  final List<String> tags;
  final List<String> imagePaths;
  final bool pinned;
}

class NoteEditorScreen extends StatefulWidget {
  final NoteService noteService;
  final String? noteId; // null means we are creating a new note.
  final String initialTitle;
  final String initialText;
  final ImagePicker?
  imagePicker; // Optional, so tests can inject a fake picker.

  const NoteEditorScreen({
    super.key,
    required this.noteService,
    this.noteId,
    this.initialTitle = '',
    this.initialText = '',
    this.imagePicker,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final TextEditingController _titleController = TextEditingController();
  final FormattingTextController _bodyController = FormattingTextController();
  final TextEditingController _closingController = TextEditingController();
  final FocusNode _bodyFocus = FocusNode();

  // Checklist is real note data, never injected into the body text.
  String _checklistHeading = '';
  List<_CheckItem> _checklist = [];
  bool _hasChecklist = false;
  List<String> _tags = [];
  List<String> _imagePaths = [];
  bool _pinned = false;
  String? _errorMessage;
  late final String _initialBody;

  // Remember the last text selection so toolbar actions still work when
  // tapping a tool moves focus away from the body field.
  TextSelection _savedSelection = const TextSelection.collapsed(offset: 0);

  // Undo/redo history (simple snapshots of the editor state).
  final List<_Snapshot> _undoStack = [];
  final List<_Snapshot> _redoStack = [];

  bool get _isEditing => widget.noteId != null;

  Note? get _originalNote {
    return _isEditing
        ? widget.noteService.noteBook.findById(widget.noteId!)
        : null;
  }

  bool get _canUndo => _undoStack.isNotEmpty;
  bool get _canRedo => _redoStack.isNotEmpty;

  // Same word-count rule as Note.wordCount, so the footer stays in sync.
  int get _wordCount {
    final note = Note(
      title: _titleController.text,
      text: _bodyController.text,
      checklistHeading: _hasChecklist ? _checklistHeading : '',
      checklist: _hasChecklist
          ? _checklist.map((item) => ChecklistItem(label: item.label)).toList()
          : const [],
      closingLine: _hasChecklist ? _closingController.text : '',
    );
    return note.wordCount;
  }

  bool get _hasChanges {
    final note = _originalNote;
    return _titleController.text != widget.initialTitle ||
        _bodyController.text.trim() != _initialBody ||
        _checklistHeading != (note?.checklistHeading ?? '') ||
        _checklist
                .map((i) => '${i.isChecked ? '1' : '0'}${i.label}')
                .join('\n') !=
            (note?.checklist
                    .map((i) => '${i.isChecked ? '1' : '0'}${i.label}')
                    .join('\n') ??
                '') ||
        _closingController.text != (note?.closingLine ?? '') ||
        _tags.join(',') != (note?.tags ?? const <String>[]).join(',') ||
        _imagePaths.join(',') !=
            (note?.imagePaths ?? const <String>[]).join(',') ||
        _pinned != (note?.isPinned ?? false);
  }

  @override
  void initState() {
    super.initState();
    final note = _originalNote;
    _titleController.text = widget.initialTitle;
    _bodyController.text = widget.initialText.trim();
    _initialBody = _bodyController.text.trim();

    // Load checklist data from the note itself (no parsing magic headings).
    _checklistHeading = note?.checklistHeading ?? '';
    _checklist = (note?.checklist ?? const <ChecklistItem>[])
        .map((item) => _CheckItem(label: item.label, isChecked: item.isChecked))
        .toList();
    _closingController.text = note?.closingLine ?? '';
    _hasChecklist =
        _checklistHeading.isNotEmpty ||
        _checklist.isNotEmpty ||
        _closingController.text.isNotEmpty;

    _tags = List<String>.from(note?.tags ?? const []);
    _imagePaths = List<String>.from(note?.imagePaths ?? const []);
    _pinned = note?.isPinned ?? false;

    _bodyController.addListener(_rememberSelection);
    _titleController.addListener(_onDraftChanged);
    _closingController.addListener(_onDraftChanged);
  }

  void _rememberSelection() {
    final next = _bodyController.selection;
    if (next != _savedSelection) {
      _savedSelection = next;
    }
    // Refresh toolbar/status as the user types or moves the cursor.
    if (mounted) setState(() {});
  }

  void _onDraftChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _bodyController.removeListener(_rememberSelection);
    _titleController.removeListener(_onDraftChanged);
    _closingController.removeListener(_onDraftChanged);
    for (final item in _checklist) {
      item.dispose();
    }
    _titleController.dispose();
    _bodyController.dispose();
    _closingController.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  List<ChecklistItem> get _checklistData => _checklist
      .map(
        (item) =>
            ChecklistItem(label: item.label.trim(), isChecked: item.isChecked),
      )
      .where((item) => item.label.isNotEmpty)
      .toList();

  // --- Undo / redo ----------------------------------------------------------
  _Snapshot _capture() {
    return _Snapshot(
      title: _titleController.text,
      body: _bodyController.text,
      closing: _closingController.text,
      checklistHeading: _checklistHeading,
      hasChecklist: _hasChecklist,
      checklist: _checklistData,
      tags: List<String>.from(_tags),
      imagePaths: List<String>.from(_imagePaths),
      pinned: _pinned,
    );
  }

  void _restore(_Snapshot snapshot) {
    for (final item in _checklist) {
      item.dispose();
    }
    _titleController.text = snapshot.title;
    _bodyController.text = snapshot.body;
    _closingController.text = snapshot.closing;
    _checklistHeading = snapshot.checklistHeading;
    _hasChecklist = snapshot.hasChecklist;
    _checklist = snapshot.checklist
        .map((item) => _CheckItem(label: item.label, isChecked: item.isChecked))
        .toList();
    _tags = List<String>.from(snapshot.tags);
    _imagePaths = List<String>.from(snapshot.imagePaths);
    _pinned = snapshot.pinned;
  }

  // Remember the state before an edit or toolbar action.
  void _recordUndo() {
    _undoStack.add(_capture());
    if (_undoStack.length > 50) _undoStack.removeAt(0);
    _redoStack.clear();
  }

  void _undo() {
    if (!_canUndo) return;
    _redoStack.add(_capture());
    _restore(_undoStack.removeLast());
    setState(() {});
  }

  void _redo() {
    if (!_canRedo) return;
    _undoStack.add(_capture());
    _restore(_redoStack.removeLast());
    setState(() {});
  }

  // --- Toolbar actions ------------------------------------------------------
  void _applyFormat(FormatResult Function(TextEditingController) action) {
    // Restore the selection saved before the tool was tapped.
    if (_bodyController.selection.isCollapsed &&
        !_savedSelection.isCollapsed &&
        _savedSelection.end <= _bodyController.text.length) {
      _bodyController.selection = _savedSelection;
    }
    _recordUndo();
    final result = action(_bodyController);
    _bodyController.value = TextEditingValue(
      text: result.text,
      selection: result.selection,
    );
    setState(() {});
    // Keep the keyboard up so the user sees the formatting take effect.
    FocusScope.of(context).requestFocus(_bodyFocus);
  }

  void _toggleChecklist() {
    _recordUndo();
    setState(() {
      _hasChecklist = !_hasChecklist;
      if (_hasChecklist && _checklist.isEmpty) {
        // No fake heading is added to the note text.
        _checklist = [_CheckItem(label: '')];
      }
    });
  }

  void _togglePin() {
    _recordUndo();
    setState(() => _pinned = !_pinned);
  }

  Future<void> _showTagDialog() async {
    final input = await showDialog<String>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => const _TagDialog(),
    );
    if (!mounted || input == null) return;

    var tag = input
        .trim()
        .replaceAll('#', '')
        .replaceAll(RegExp(r'\s+'), '')
        .toLowerCase();
    if (tag.isEmpty) return;
    tag = '#$tag';
    if (_tags.contains(tag)) return;
    _recordUndo();
    setState(() => _tags.add(tag));
  }

  Future<void> _pickImage() async {
    try {
      final picked = await (widget.imagePicker ?? ImagePicker()).pickImage(
        source: ImageSource.gallery,
      );
      if (!mounted || picked == null) return;
      _recordUndo();
      setState(() => _imagePaths.add(picked.path));
    } catch (_) {
      // Picking photos is unavailable on some platforms (for example tests).
    }
  }

  // --- Save, delete, and back -----------------------------------------------
  Future<void> _handleBack() async {
    if (!_hasChanges) {
      Navigator.of(context).pop(const NoteEditorResult());
      return;
    }
    final action = await showDialog<String>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => const UnsavedChangesDialog(),
    );
    if (!mounted || action == null || action == 'cancel') return;
    if (action == 'discard') {
      Navigator.of(context).pop(const NoteEditorResult());
      return;
    }
    if (action == 'save') await _save();
  }

  Future<void> _save() async {
    final title = _titleController.text;
    final text = _bodyController.text.trim();
    final checklist = _hasChecklist ? _checklistData : const <ChecklistItem>[];
    try {
      // NoteService handles validation and duplicate detection.
      if (_isEditing) {
        widget.noteService.editNote(
          widget.noteId!,
          title,
          text,
          isPinned: _pinned,
          tags: _tags,
          imagePaths: _imagePaths,
          checklistHeading: _hasChecklist ? _checklistHeading : '',
          checklist: checklist,
          closingLine: _hasChecklist ? _closingController.text.trim() : '',
        );
      } else {
        widget.noteService.createNote(
          title,
          text,
          isPinned: _pinned,
          tags: _tags,
          imagePaths: _imagePaths,
          checklistHeading: _hasChecklist ? _checklistHeading : '',
          checklist: checklist,
          closingLine: _hasChecklist ? _closingController.text.trim() : '',
        );
      }
      if (!mounted) return;
      final words = Note(
        title: title,
        text: text,
        checklistHeading: _hasChecklist ? _checklistHeading : '',
        checklist: checklist,
        closingLine: _hasChecklist ? _closingController.text.trim() : '',
      ).wordCount;
      Navigator.of(context)
          .pop(NoteEditorResult(saved: true, shortNote: words < 5));
    } on DuplicateNoteException catch (e) {
      final openExisting = await showDialog<bool>(
        context: context,
        barrierColor: Colors.black54,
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

  Future<void> _delete() async {
    final title = _titleController.text.trim();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) =>
          DeleteNoteDialog(noteTitle: title.isEmpty ? 'Untitled' : title),
    );
    if (confirmed != true || !_isEditing) return;
    widget.noteService.deleteNote(widget.noteId!);
    if (!mounted) return;
    Navigator.of(context).pop(const NoteEditorResult(deleted: true));
  }

  String _formatTime(DateTime dateTime) {
    final hour24 = dateTime.hour;
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final period = hour24 < 12 ? 'AM' : 'PM';
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  String get _dateLabel {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final date = _originalNote?.createdAt ?? DateTime.now();
    return '${months[date.month - 1]} ${date.day}, ${date.year} · ${_formatTime(date)}';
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
        backgroundColor: kBackground,
        appBar: _buildTopBar(),
        // Column keeps both bars visible while the note scrolls with the keyboard.
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMetaRow(),
                      const SizedBox(height: 20),
                      _buildTitleField(),
                      const SizedBox(height: 8),
                      Text(
                        _dateLabel,
                        style: const TextStyle(fontSize: 12, color: kMuted),
                      ),
                      if (_tags.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _buildTagChips(),
                      ],
                      const SizedBox(height: 24),
                      _buildBodyField(),
                      if (_imagePaths.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildImages(),
                      ],
                      if (_hasChecklist) _buildChecklistSection(),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: kDeleteRed,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              _buildToolbar(),
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  // 1. Top bar: purple "< Notes" back button and purple "Save" button.
  PreferredSizeWidget _buildTopBar() {
    return AppBar(
      backgroundColor: kBackground,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      titleSpacing: 16,
      title: TextButton.icon(
        onPressed: _handleBack,
        icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: kPurple),
        label: const Text(
          'Notes',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: kPurple,
          ),
        ),
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: const Size(48, 48),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 24),
          child: ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: kPurple,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Save'),
          ),
        ),
      ],
    );
  }

  // 2. Small gray "NOTE" label and save/draft status.
  Widget _buildMetaRow() {
    final note = _originalNote;
    final status = _hasChanges
        ? 'Unsaved draft'
        : (note == null
              ? 'New note'
              : 'Last saved ${_formatTime(note.createdAt)}');
    return Row(
      children: [
        const Text(
          'NOTE',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: kMuted,
          ),
        ),
        if (_pinned) ...[
          const SizedBox(width: 8),
          const Icon(Icons.push_pin, size: 13, color: kPurple),
        ],
        const Spacer(),
        Text(
          status,
          style: TextStyle(
            fontSize: 12,
            color: _hasChanges ? kPurple : kMuted,
            fontWeight: _hasChanges ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  // 3. Large bold editable title (wraps onto two lines on narrow phones).
  Widget _buildTitleField() {
    return TextField(
      controller: _titleController,
      maxLines: null,
      textInputAction: TextInputAction.next,
      onTap: _recordUndo,
      cursorColor: kPurple,
      style: const TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        color: kText,
        height: 1.2,
        letterSpacing: -0.5,
      ),
      decoration: const InputDecoration(
        hintText: 'Note title',
        hintStyle: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: kMuted,
        ),
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        isDense: true,
      ),
    );
  }

  // 5. Editable note body (never contains checklist text or headings).
  Widget _buildBodyField() {
    return TextField(
      controller: _bodyController,
      focusNode: _bodyFocus,
      maxLines: null,
      keyboardType: TextInputType.multiline,
      onTap: _recordUndo,
      cursorColor: kPurple,
      style: const TextStyle(fontSize: 15, height: 1.6, color: kText),
      decoration: const InputDecoration(
        hintText: 'Write your note...',
        hintStyle: TextStyle(fontSize: 15, color: kMuted),
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        isDense: true,
      ),
    );
  }

  // 6-8. Optional heading, real checklist rows, and optional closing line.
  Widget _buildChecklistSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        if (_checklistHeading.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              _checklistHeading,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: kText,
              ),
            ),
          ),
        for (int i = 0; i < _checklist.length; i++) ...[
          _buildChecklistItem(_checklist[i]),
          const SizedBox(height: 12),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () {
              _recordUndo();
              setState(() => _checklist.add(_CheckItem(label: '')));
            },
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Add item'),
            style: TextButton.styleFrom(
              foregroundColor: kPurple,
              padding: const EdgeInsets.symmetric(vertical: 4),
              minimumSize: const Size(48, 36),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _closingController,
          maxLines: null,
          onTap: _recordUndo,
          cursorColor: kPurple,
          style: const TextStyle(fontSize: 14, color: kMuted),
          decoration: const InputDecoration(
            hintText: 'Closing line (optional)',
            hintStyle: TextStyle(fontSize: 14, color: kMuted),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
          ),
        ),
      ],
    );
  }

  Widget _buildChecklistItem(_CheckItem item) {
    return Semantics(
      checked: item.isChecked,
      child: InkWell(
        onTap: () {
          _recordUndo();
          setState(() => item.isChecked = !item.isChecked);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: item.isChecked ? kMuted : Colors.transparent,
                  border: Border.all(
                    color: item.isChecked ? kMuted : kPurple,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: item.isChecked
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: item.controller,
                  onTap: _recordUndo,
                  onChanged: (_) => setState(() {}),
                  maxLines: null,
                  cursorColor: kPurple,
                  style: TextStyle(
                    fontSize: 14.5,
                    color: item.isChecked ? kMuted : kText,
                    decoration: item.isChecked
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Checklist item',
                    hintStyle: TextStyle(fontSize: 14.5, color: kMuted),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tag chips shown under the date; tap x to remove a tag.
  Widget _buildTagChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final tag in _tags)
          Chip(
            label: Text(
              tag,
              style: const TextStyle(fontSize: 12, color: kPurple),
            ),
            backgroundColor: kLightPurple,
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            onDeleted: () {
              _recordUndo();
              setState(() => _tags.remove(tag));
            },
          ),
      ],
    );
  }

  // Photo thumbnails picked from the phone.
  Widget _buildImages() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final path in _imagePaths)
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: kIsWeb
                    ? Container(
                        width: 84,
                        height: 84,
                        color: kLightPurple,
                        child: const Icon(Icons.image, color: kPurple),
                      )
                    : Image.file(
                        File(path),
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 84,
                          height: 84,
                          color: kLightPurple,
                          child: const Icon(Icons.image, color: kPurple),
                        ),
                      ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: CircleAvatar(
                  radius: 11,
                  backgroundColor: kText.withValues(alpha: 0.7),
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 12,
                      color: Colors.white,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      _recordUndo();
                      setState(() => _imagePaths.remove(path));
                    },
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  // One toolbar area with every editing tool visible (wraps on small phones).
  Widget _buildToolbar() {
    final prefix = currentLinePrefix(_bodyController);
    final boldOn = isWrappedBy(_bodyController, '**');
    final highlightOn = isWrappedBy(_bodyController, '==');
    return Container(
      decoration: const BoxDecoration(
        color: kToolbar,
        border: Border(top: BorderSide(color: kDivider)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 2,
          runSpacing: 4,
          children: [
            _toolButton(
              'Checklist',
              Icons.checklist,
              _hasChecklist,
              _toggleChecklist,
            ),
            _toolButton(
              'Bold',
              Icons.format_bold,
              boldOn,
              () => _applyFormat((c) => toggleWrap(c, '**')),
            ),
            _toolButton(
              'Highlight',
              Icons.highlight,
              highlightOn,
              () => _applyFormat((c) => toggleWrap(c, '==')),
            ),
            _toolButton(
              'Bullet list',
              Icons.format_list_bulleted,
              prefix == '- ',
              () => _applyFormat((c) => toggleLinePrefix(c, '- ')),
            ),
            _toolButton(
              'Numbered list',
              Icons.format_list_numbered,
              prefix == '1. ',
              () =>
                  _applyFormat((c) => toggleLinePrefix(c, '', numbered: true)),
            ),
            _toolButton(
              'Heading',
              Icons.title,
              prefix == '## ',
              () => _applyFormat((c) => toggleLinePrefix(c, '## ')),
            ),
            _toolButton(
              _pinned ? 'Unpin note' : 'Pin note',
              _pinned ? Icons.push_pin : Icons.push_pin_outlined,
              _pinned,
              _togglePin,
            ),
            _toolButton('Tags', Icons.tag, _tags.isNotEmpty, _showTagDialog),
            _toolButton('Undo', Icons.undo, false, _undo, enabled: _canUndo),
            _toolButton('Redo', Icons.redo, false, _redo, enabled: _canRedo),
            _toolButton(
              'Add image',
              Icons.add_photo_alternate_outlined,
              _imagePaths.isNotEmpty,
              _pickImage,
            ),
          ],
        ),
      ),
    );
  }

  // One tool in the bar: a small icon with a visible label.
  Widget _toolButton(
    String label,
    IconData icon,
    bool active,
    VoidCallback onPressed, {
    bool enabled = true,
  }) {
    final color = !enabled
        ? kMuted.withValues(alpha: 0.35)
        : active
        ? kPurple
        : kMuted;
    return Semantics(
      key: Key('tool_$label'),
      button: true,
      enabled: enabled,
      label: label,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 56,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          decoration: active
              ? BoxDecoration(
                  color: kLightPurple,
                  borderRadius: BorderRadius.circular(10),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: color),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 9. Bottom bar: live word count and the red Delete button.
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 16, 12),
      decoration: const BoxDecoration(
        color: kBackground,
        border: Border(top: BorderSide(color: kDivider)),
      ),
      child: Row(
        children: [
          Text(
            '$_wordCount words',
            style: const TextStyle(fontSize: 13, color: kMuted),
          ),
          const Spacer(),
          if (_isEditing)
            TextButton.icon(
              onPressed: _delete,
              icon: const Icon(
                Icons.delete_outline,
                size: 18,
                color: kDeleteRed,
              ),
              label: const Text(
                'Delete',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: kDeleteRed,
                ),
              ),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
            ),
        ],
      ),
    );
  }
}

// Dialog for adding a tag like #school or #ideas.
class _TagDialog extends StatefulWidget {
  const _TagDialog();

  @override
  State<_TagDialog> createState() => _TagDialogState();
}

class _TagDialogState extends State<_TagDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a tag'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: '#school'),
            onSubmitted: (value) => Navigator.of(context).pop(value),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final tag in const ['#school', '#ideas', '#personal'])
                ActionChip(
                  label: Text(tag),
                  onPressed: () => Navigator.of(context).pop(tag),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Add'),
        ),
      ],
    );
  }
}
