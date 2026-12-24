import 'package:uuid/uuid.dart';

const uuid = Uuid();

// One real checklist row stored on the note (not hidden in the text).
class ChecklistItem {
  const ChecklistItem({required this.label, this.isChecked = false});

  final String label;
  final bool isChecked;

  ChecklistItem copyWith({String? label, bool? isChecked}) {
    return ChecklistItem(
      label: label ?? this.label,
      isChecked: isChecked ?? this.isChecked,
    );
  }
}

int _countWords(String value) {
  final clean = value.trim();
  return clean.isEmpty ? 0 : clean.split(RegExp(r'\s+')).length;
}

class Note {
  final String id;
  final String title;
  final String text;
  final DateTime createdAt;
  final bool isPinned;
  final List<String> tags;
  final List<String> imagePaths;
  final String checklistHeading;
  final List<ChecklistItem> checklist;
  final String closingLine;

  Note({
    required this.title,
    required this.text,
    DateTime? createdAt,
    String? id,
    this.isPinned = false,
    this.tags = const [],
    this.imagePaths = const [],
    this.checklistHeading = '',
    this.checklist = const [],
    this.closingLine = '',
  }) : id = id ?? uuid.v1(),
       createdAt = createdAt ?? DateTime.now();

  // Words in the body plus the real checklist data.
  int get wordCount {
    return _countWords(text) +
        _countWords(checklistHeading) +
        checklist.fold<int>(0, (sum, item) => sum + _countWords(item.label)) +
        _countWords(closingLine);
  }

  bool get countsForStreak => wordCount >= 5;
}
