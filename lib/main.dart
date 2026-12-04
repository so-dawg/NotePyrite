import 'package:flutter/material.dart';

import 'package:notepyrite/screens/home_screen.dart';

void main() {
  runApp(const NotePyriteApp());
}

class NotePyriteApp extends StatelessWidget {
  const NotePyriteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NotePyrite',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
