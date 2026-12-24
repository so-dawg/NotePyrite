import 'package:flutter/material.dart';

import 'package:notepyrite/screens/notes_screen.dart';

void main() {
  runApp(const NotePyriteApp());
}

class NotePyriteApp extends StatelessWidget {
  const NotePyriteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NotePyrite',
      theme: ThemeData(
        // Purple accent and off-white background used across the app.
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B4BB7)),
        scaffoldBackgroundColor: const Color(0xFFFAF9F6),
        useMaterial3: true,
      ),
      home: const NotesScreen(),
    );
  }
}
