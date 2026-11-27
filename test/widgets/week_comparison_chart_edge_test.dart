import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/plan_stats.dart';
import 'package:mealplan/widgets/week_comparison_chart.dart';

void main() {
  group('WeekComparisonChart edge cases', () {
    testWidgets('renders zero-count weeks cleanly without division by zero', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WeekComparisonChart(
              selectedWeekStartKey: '2026-11-23',
              weeklyTrend: <WeeklyMealCount>[
                WeeklyMealCount(
                  weekStartKey: '2026-11-16',
                  weekLabel: 'Nov 16',
                  mealCount: 0,
                  slotsFilled: 0,
                ),
                WeeklyMealCount(
                  weekStartKey: '2026-11-23',
                  weekLabel: 'Nov 23',
                  mealCount: 0,
                  slotsFilled: 0,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('0'), findsNWidgets(2));
      expect(find.text('Nov 16'), findsOneWidget);
      expect(find.text('Nov 23'), findsOneWidget);
    });
  });
}
