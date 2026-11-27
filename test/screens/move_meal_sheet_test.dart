import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/move_meal_sheet.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('showMoveMealSheet', () {
    testWidgets('moves planned meal to selected day and slot', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      final PlannedMeal meal = await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.lunch,
        customTitle: 'Soup Bowl',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () => showMoveMealSheet(
                      context,
                      controller: controller,
                      meal: meal,
                    ),
                    child: const Text('Open Move'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Move'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Dinner'));
      await tester.pump();

      await tester.tap(find.text('Move Meal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(controller.mealForSlot('2026-11-23', MealType.lunch), isNull);
      expect(
        controller.mealForSlot('2026-11-23', MealType.dinner)?.customTitle,
        'Soup Bowl',
      );
    });
  });
}
