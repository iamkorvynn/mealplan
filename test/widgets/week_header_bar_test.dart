import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/widgets/week_header_bar.dart';

void main() {
  group('WeekHeaderBar', () {
    testWidgets('hides jump button on current week and triggers prev/next', (
      WidgetTester tester,
    ) async {
      int prevCalls = 0;
      int nextCalls = 0;
      int jumpCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WeekHeaderBar(
              weekStart: DateTime(2026, 11, 23),
              isThisWeek: true,
              onPreviousWeek: () => prevCalls++,
              onNextWeek: () => nextCalls++,
              onJumpToThisWeek: () => jumpCalls++,
            ),
          ),
        ),
      );

      expect(find.text('Nov 23 – 29'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);
      expect(find.byIcon(Icons.today), findsNothing);

      await tester.tap(find.byTooltip('Previous week'));
      await tester.tap(find.byTooltip('Next week'));
      await tester.pump();
      expect(prevCalls, 1);
      expect(nextCalls, 1);
      expect(jumpCalls, 0);
    });

    testWidgets('shows This week jump button when viewing another week', (
      WidgetTester tester,
    ) async {
      int jumpCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WeekHeaderBar(
              weekStart: DateTime(2026, 11, 30),
              isThisWeek: false,
              onPreviousWeek: () {},
              onNextWeek: () {},
              onJumpToThisWeek: () => jumpCalls++,
            ),
          ),
        ),
      );

      expect(find.text('Nov 30 – Dec 6'), findsOneWidget);
      await tester.tap(find.text('This week'));
      await tester.pump();
      expect(jumpCalls, 1);
    });
  });
}
