import 'package:flutter_test/flutter_test.dart';

import 'package:notepyrite/main.dart';

void main() {
  testWidgets('app starts on the note home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotePyriteApp());

    expect(find.text('NotePyrite'), findsOneWidget);
    expect(find.text('Your thoughts, one day at a time.'), findsOneWidget);
    expect(find.text('Small things, good days'), findsOneWidget);
  });
}
