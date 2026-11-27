import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/widgets/week_header_bar.dart';

void main() {
  group('WeekHeaderBar edge cases', () {
    testWidgets('formats cross-year week range cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WeekHeaderBar(
              weekStart: DateTime(2026, 12, 28),
              isThisWeek: false,
              onPreviousWeek: () {},
              onNextWeek: () {},
              onJumpToThisWeek: () {},
            ),
          ),
        ),
      );

      expect(find.text('Dec 28 – Jan 3'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);
    });
  });
}
