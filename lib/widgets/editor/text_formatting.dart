import 'package:flutter/material.dart';

import 'package:notepyrite/theme/app_colors.dart';

// A formatting change always returns the new text and the new cursor position.
class FormatResult {
  const FormatResult(this.text, this.selection);

  final String text;
  final TextSelection selection;
}

// A text controller that shows formatting directly in the editor.
// Marker characters stay in the actual text (keeps cursor/indexes stable)
// but are rendered invisible so normal users only see the formatted result.
class FormattingTextController extends TextEditingController {
  FormattingTextController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final base = style ?? const TextStyle();
    // Invisible but still present in the string (safe for cursor offsets).
    final hidden = base.copyWith(
      color: Colors.transparent,
      fontSize: 0.01,
      letterSpacing: 0,
      height: 0.01,
    );

    final lines = text.split('\n');
    final spans = <InlineSpan>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (i > 0) spans.add(TextSpan(text: '\n', style: base));

      // Heading: hide "## " and show the rest bigger and bold.
      if (line.startsWith('## ')) {
        spans.add(TextSpan(text: '## ', style: hidden));
        spans.addAll(
          _inlineSpans(
            line.substring(3),
            base.copyWith(
              fontSize: (base.fontSize ?? 15) + 2,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
            hidden,
          ),
        );
        continue;
      }

      // Bullet: style "- " as a simple purple list marker (same text = safe cursor).
      if (line.startsWith('- ')) {
        spans.add(
          TextSpan(
            text: '- ',
            style: base.copyWith(color: kPurple, fontWeight: FontWeight.w700),
          ),
        );
        spans.addAll(_inlineSpans(line.substring(2), base, hidden));
        continue;
      }

      // Numbered list: keep the number visible (easy to understand).
      final number = RegExp(r'^(\d+\. )').firstMatch(line);
      if (number != null) {
        spans.add(
          TextSpan(
            text: number.group(1),
            style: base.copyWith(color: kPurple, fontWeight: FontWeight.w600),
          ),
        );
        spans.addAll(_inlineSpans(line.substring(number.end), base, hidden));
        continue;
      }

      spans.addAll(_inlineSpans(line, base, hidden));
    }

    return TextSpan(style: base, children: spans);
  }

  List<InlineSpan> _inlineSpans(String line, TextStyle base, TextStyle hidden) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'(\*\*.*?\*\*|==.*?==)');
    int cursor = 0;

    for (final match in pattern.allMatches(line)) {
      if (match.start > cursor) {
        spans.add(
          TextSpan(text: line.substring(cursor, match.start), style: base),
        );
      }
      final token = match.group(0)!;
      final isBold = token.startsWith('**');
      final marker = isBold ? '**' : '==';
      final content = token.substring(2, token.length - 2);
      // Hide markers; show the content with real formatting.
      spans.add(TextSpan(text: marker, style: hidden));
      spans.add(
        TextSpan(
          text: content,
          style: base.copyWith(
            fontWeight: isBold ? FontWeight.w700 : base.fontWeight,
            backgroundColor: isBold ? null : kHighlight,
          ),
        ),
      );
      spans.add(TextSpan(text: marker, style: hidden));
      cursor = match.end;
    }

    if (cursor < line.length) {
      spans.add(TextSpan(text: line.substring(cursor), style: base));
    }
    if (spans.isEmpty) spans.add(TextSpan(text: line, style: base));
    return spans;
  }
}

// Wrap or unwrap the selected text with ** (bold) or == (highlight).
FormatResult toggleWrap(TextEditingController controller, String marker) {
  final text = controller.text;
  final selection = controller.selection;
  final start = selection.start.clamp(0, text.length);
  final end = selection.end.clamp(0, text.length);
  final selected = text.substring(start, end);

  // Already wrapped? Remove the markers instead.
  if (selected.length >= marker.length * 2 &&
      selected.startsWith(marker) &&
      selected.endsWith(marker)) {
    final inner = selected.substring(
      marker.length,
      selected.length - marker.length,
    );
    return FormatResult(
      text.replaceRange(start, end, inner),
      TextSelection.collapsed(offset: start + inner.length),
    );
  }

  // If cursor is inside an existing formatted span, unwrap it.
  final before = text.substring(0, start);
  final after = text.substring(end);
  final openBefore = before.lastIndexOf(marker);
  final closeAfter = after.indexOf(marker);
  if (selection.isCollapsed && openBefore != -1 && closeAfter != -1) {
    final inner = text.substring(openBefore + marker.length, end + closeAfter);
    final newText = text.replaceRange(
      openBefore,
      end + closeAfter + marker.length,
      inner,
    );
    return FormatResult(
      newText,
      TextSelection.collapsed(
        offset: openBefore + (start - openBefore - marker.length),
      ),
    );
  }

  // No selection: insert markers and place cursor in the middle so the next
  // typed words get the formatting.
  if (selection.isCollapsed) {
    final inserted = '$marker$marker';
    return FormatResult(
      text.replaceRange(start, end, inserted),
      TextSelection.collapsed(offset: start + marker.length),
    );
  }

  final inserted = '$marker$selected$marker';
  return FormatResult(
    text.replaceRange(start, end, inserted),
    TextSelection(
      baseOffset: start + marker.length,
      extentOffset: start + marker.length + selected.length,
    ),
  );
}

// Is the cursor/selection inside a marker pair like **...** or ==...==?
bool isWrappedBy(TextEditingController controller, String marker) {
  final text = controller.text;
  final sel = controller.selection;
  final start = sel.start.clamp(0, text.length);
  final end = sel.end.clamp(0, text.length);
  final selected = text.substring(start, end);
  if (selected.length >= marker.length * 2 &&
      selected.startsWith(marker) &&
      selected.endsWith(marker)) {
    return true;
  }
  final before = text.substring(0, start);
  final after = text.substring(end);
  return before.lastIndexOf(marker) != -1 &&
      after.contains(marker) &&
      // Avoid matching across different formatted spans in simple cases.
      !before
          .substring(before.lastIndexOf(marker) + marker.length)
          .contains('\n\n');
}

// Returns the line prefix at the cursor: '## ', '- ', numbered, or ''.
String currentLinePrefix(TextEditingController controller) {
  final text = controller.text;
  if (text.isEmpty) return '';
  final start = controller.selection.start.clamp(0, text.length);
  final lineStart = start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
  final next = text.indexOf('\n', lineStart);
  final line = text.substring(lineStart, next == -1 ? text.length : next);
  if (line.startsWith('## ')) return '## ';
  if (line.startsWith('- ')) return '- ';
  if (RegExp(r'^\d+\. ').hasMatch(line)) return '1. ';
  return '';
}

// Add or remove a prefix on every line touched by the cursor/selection.
// Used for "- " bullets, "## " headings, and "1. " numbered lists.
FormatResult toggleLinePrefix(
  TextEditingController controller,
  String prefix, {
  bool numbered = false,
}) {
  final text = controller.text;
  final selection = controller.selection;
  final start = selection.start.clamp(0, text.length);
  final end = selection.end.clamp(0, text.length);

  final lineStart = start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
  final nextNewline = text.indexOf('\n', end);
  final lineEnd = nextNewline == -1 ? text.length : nextNewline;

  final lines = text.substring(lineStart, lineEnd).split('\n');
  final numberPattern = RegExp(r'^\d+\. ');
  // Any list or heading marker can be swapped for another tool's marker.
  final anyMarker = RegExp(r'^(?:- |## |\d+\. )');
  final alreadyFormatted = lines.every(
    (line) => numbered ? numberPattern.hasMatch(line) : line.startsWith(prefix),
  );

  final updated = <String>[];
  for (int i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (alreadyFormatted) {
      updated.add(
        numbered
            ? line.replaceFirst(numberPattern, '')
            : line.replaceFirst(prefix, ''),
      );
    } else {
      final label = numbered ? '${i + 1}. ' : prefix;
      updated.add('$label${line.replaceFirst(anyMarker, '')}');
    }
  }

  final replacement = updated.join('\n');
  return FormatResult(
    text.replaceRange(lineStart, lineEnd, replacement),
    TextSelection.collapsed(offset: lineStart + replacement.length),
  );
}
