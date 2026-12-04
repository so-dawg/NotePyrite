import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/main.dart';

void main() {
  testWidgets('app starts on the note home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotePyriteApp());

    expect(find.text('NotePyrite'), findsOneWidget);
    expect(find.text('No notes yet.'), findsOneWidget);
  });
}
