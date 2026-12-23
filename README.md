# NotePyrite

A small Flutter note-taking app for writing quick notes, editing them, building a writing habit, and avoiding duplicate notes.

## Features

- Create, edit, delete notes
- Search notes by title or text
- Daily in-app reminder to write
- Writing streak tracking
- Duplicate note detection

## User stories

- **US-1**: Create a note quickly.
- **US-2**: Edit an existing note.
- **US-3**: Delete a note with confirmation.
- **US-4**: Get a daily reminder and open a new note.
- **US-5**: Search notes by word.
- **US-6**: See writing streak and best streak.
- **US-7**: Prevent duplicate notes (same title and text, ignoring spaces/case).

## Project structure

```text
lib/
├── main.dart
├── models/
│   ├── note.dart
│   ├── note_book.dart
│   ├── reminder.dart
│   └── writing_streak.dart
├── screens/
│   ├── home_screen.dart
│   ├── note_editor_screen.dart
│   └── writing_habit_screen.dart
├── service/
│   ├── duplicate_checker.dart
│   ├── note_exception.dart
│   ├── note_service.dart
│   ├── reminder_service.dart
│   └── streak_calculator.dart
└── widgets/
    ├── editor/
    │   └── note_form.dart
    ├── home/
    │   ├── note_card.dart
    │   ├── note_list_section.dart
    │   └── note_search_section.dart
    └── shared/
        ├── app_button.dart
        ├── app_text_field.dart
        ├── delete_note_dialog.dart
        ├── duplicate_note_dialog.dart
        ├── reminder_banner.dart
        ├── streak_card.dart
        └── unsaved_changes_dialog.dart
```

## Run

```bash
flutter pub get
flutter run
```

## Test

```bash
flutter analyze
flutter test
```
