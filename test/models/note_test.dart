import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/models/note.dart';

void main() {
  group('Note.wordCount', () {
    test('counts words separated by single spaces', () {
      final note = Note(title: 'Title', text: 'one two three four five');

      expect(note.wordCount, 5);
      expect(note.countsForStreak, isTrue);
    });

    test('ignores repeated spaces, tabs, and newlines', () {
      final note = Note(title: 'Title', text: 'one  two\nthree\tfour five');

      expect(note.wordCount, 5);
      expect(note.countsForStreak, isTrue);
    });

    test('trims leading and trailing whitespace', () {
      final note = Note(title: 'Title', text: '  one two  ');

      expect(note.wordCount, 2);
    });

    test('returns zero for blank text', () {
      final note = Note(title: 'Title', text: '   \n\t ');

      expect(note.wordCount, 0);
      expect(note.countsForStreak, isFalse);
    });

    test('fewer than five words does not count for the streak', () {
      final note = Note(title: 'Title', text: 'one two three four');

      expect(note.wordCount, 4);
      expect(note.countsForStreak, isFalse);
    });
  });
}
