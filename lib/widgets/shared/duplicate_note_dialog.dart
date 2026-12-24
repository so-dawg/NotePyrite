import 'package:flutter/material.dart';

import 'package:notepyrite/models/note.dart';
import 'package:notepyrite/theme/app_colors.dart';

// Popup shown when saving a draft that matches an existing note.
class DuplicateNoteDialog extends StatelessWidget {
  final Note existingNote;

  const DuplicateNoteDialog({super.key, required this.existingNote});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Small purple copy icon.
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: kLightPurple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.copy_rounded, color: kPurple, size: 22),
            ),
            const SizedBox(height: 18),
            const Text(
              'This note already exists',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: kText,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'A matching note is already in your notebook. Edit this draft before saving.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, height: 1.5, color: kMuted),
            ),
            const SizedBox(height: 22),
            // Purple button: close popup and keep editing.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPurple,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Edit draft',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Light gray button: open the matching note.
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFF3F2F7),
                  foregroundColor: kText,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'View existing note',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
