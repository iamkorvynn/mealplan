import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/week_planner_screen.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('WeekPlannerScreen save custom meal as recipe', () {
    testWidgets('promotes a custom meal into recipe library from menu', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.breakfast,
        customTitle: 'Honey Granola',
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

      expect(find.text('· Quick'), findsOneWidget);
      await tester.tap(find.byTooltip('Meal actions').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Save as recipe'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(controller.recipes.single.name, 'Honey Granola');
      expect(find.text('· Quick'), findsNothing);
    });
  });
}
