import 'package:notepyrite/models/note.dart';

class DuplicateChecker {
  Note? findDuplicate(
    List<Note> notes,
    String title,
    String text, {
    String? excludeId,
  }) {
    final String newTitle = _clean(title);
    final String newText = _clean(text);

    for (Note note in notes) {
      if (note.id == excludeId) continue;

      if (_clean(note.title) == newTitle && _clean(note.text) == newText) {
        return note;
      }
    }
    return null;
  }

  bool check(List<Note> notes, String title, String text, {String? excludeId}) {
    return findDuplicate(notes, title, text, excludeId: excludeId) != null;
  }

  String _clean(String value) {
    return value.replaceAll(RegExp(r'\s'), '').toLowerCase();
  }
}
