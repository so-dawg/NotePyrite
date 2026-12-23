import 'package:flutter/material.dart';

class ReminderToggleTile extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const ReminderToggleTile({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Daily reminder'),
      subtitle: const Text('Get an in-app reminder to write'),
      value: value,
      onChanged: onChanged,
    );
  }
}
