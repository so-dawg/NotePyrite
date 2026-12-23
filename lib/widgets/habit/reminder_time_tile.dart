import 'package:flutter/material.dart';

import 'package:notepyrite/widgets/shared/app_button.dart';

class ReminderTimeTile extends StatelessWidget {
  final String timeLabel;
  final VoidCallback onChange;

  const ReminderTimeTile({
    super.key,
    required this.timeLabel,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Reminder time'),
      subtitle: Text(timeLabel),
      trailing: AppButton(label: 'Change', filled: false, onPressed: onChange),
    );
  }
}
