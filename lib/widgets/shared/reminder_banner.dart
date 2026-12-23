import 'package:flutter/material.dart';

import 'package:notepyrite/widgets/shared/app_button.dart';

class ReminderBanner extends StatelessWidget {
  final String message;
  final VoidCallback onWriteNow;
  final VoidCallback onDismiss;

  const ReminderBanner({
    super.key,
    required this.message,
    required this.onWriteNow,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: 'Dismiss',
                  filled: false,
                  onPressed: onDismiss,
                ),
                const SizedBox(width: 8),
                AppButton(label: 'Write now', onPressed: onWriteNow),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
