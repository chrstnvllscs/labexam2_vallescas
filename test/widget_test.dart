import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:labexam2_vallescas/main.dart';

void main() {
  testWidgets('Renders dark mode UI and validates empty task input',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const LabExamApp(tasksStream: Stream.empty()),
    );

    expect(find.text('Labexam2_VALLESCAS'), findsOneWidget);
    expect(find.text('Add a new task...'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);

    final BuildContext scaffoldContext = tester.element(find.byType(Scaffold));
    expect(Theme.of(scaffoldContext).brightness, Brightness.dark);

    // Tapping Add with empty input should trigger validation message.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Please enter a task before adding.'), findsOneWidget);

    // Whitespace-only input should also be rejected.
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('Please enter a task before adding.'), findsOneWidget);
  });
}
