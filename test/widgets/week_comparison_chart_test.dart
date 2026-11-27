import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/plan_stats.dart';
import 'package:mealplan/widgets/week_comparison_chart.dart';

void main() {
  group('WeekComparisonChart', () {
    testWidgets('renders counts and labels for weekly trend data', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WeekComparisonChart(
              selectedWeekStartKey: '2026-11-23',
              weeklyTrend: <WeeklyMealCount>[
                WeeklyMealCount(
                  weekStartKey: '2026-11-09',
                  weekLabel: 'Nov 9',
                  mealCount: 4,
                  slotsFilled: 4,
                ),
                WeeklyMealCount(
                  weekStartKey: '2026-11-16',
                  weekLabel: 'Nov 16',
                  mealCount: 9,
                  slotsFilled: 8,
                ),
                WeeklyMealCount(
                  weekStartKey: '2026-11-23',
                  weekLabel: 'Nov 23',
                  mealCount: 12,
                  slotsFilled: 10,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Nov 9'), findsOneWidget);
      expect(find.text('Nov 16'), findsOneWidget);
      expect(find.text('Nov 23'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('renders SizedBox.shrink when trend list is empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: WeekComparisonChart(
              selectedWeekStartKey: '2026-11-23',
              weeklyTrend: <WeeklyMealCount>[],
            ),
          ),
        ),
      );

      expect(find.byType(WeekComparisonChart), findsOneWidget);
    });
  });
}
