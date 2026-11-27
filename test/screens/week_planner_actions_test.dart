import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/week_planner_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('WeekPlannerScreen bulk actions', () {
    testWidgets('copies meals from previous week and clears current week', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();

      await controller.addPlannedMeal(
        dateKey: '2026-11-16',
        mealType: MealType.breakfast,
        customTitle: 'Copied Oatmeal',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListenableBuilder(
              listenable: controller,
              builder: (_, _) => WeekPlannerScreen(controller: controller),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Copy Last Week'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Copied Oatmeal'), findsOneWidget);
      expect(controller.selectedWeekMeals.length, 1);

      await tester.tap(find.text('Clear Week'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('Clear Week').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(controller.selectedWeekMeals, isEmpty);
      expect(find.text('Copied Oatmeal'), findsNothing);
    });
  });
}
