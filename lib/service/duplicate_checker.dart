import 'package:notepyrite/models/note.dart';

class DuplicateChecker {
  bool check(List<Note> notes, String title, String text) {
    String newTitle = _clean(title);
    String newText = _clean(text);

    for (Note note in notes) {
      if (_clean(note.title) == newTitle && _clean(note.text) == newText) {
        return true;
      }
    }
    return false;
  }

  String _clean(String value) {
    return value.replaceAll(' ', '').toLowerCase();
  }
}
