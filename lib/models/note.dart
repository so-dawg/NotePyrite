import 'package:uuid/uuid.dart';

var uuid = Uuid();
var now = DateTime.now();

class Note {
  final String id;
  final String title;
  final String text;
  final DateTime createdAt;

  Note({required this.title, required this.text, DateTime? createdAt})
    : id = uuid.v1(),
      createdAt = createdAt ?? now;

  int get wordCount {
    String clean = text.trim();
    if (clean.isEmpty) return 0;
    List<String> words = clean.split(' ');
    return words.length;
  }

  bool get countsForStreak => wordCount >= 5;
}
