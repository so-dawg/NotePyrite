import 'package:flutter/material.dart';

class WordCountLabel extends StatelessWidget {
  final int count;

  const WordCountLabel({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final counts = count >= 5;
    final text = counts
        ? '$count words (counts for streak)'
        : '$count words (write at least 5 words to count for today)';
    return Text(text, style: Theme.of(context).textTheme.bodySmall);
  }
}
