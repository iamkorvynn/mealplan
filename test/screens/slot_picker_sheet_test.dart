import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/screens/slot_picker_sheet.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('showSlotPickerSheet', () {
    testWidgets('picks a saved recipe and adds it to the target slot', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();
      await controller.addRecipe(
        name: 'Berry Parfait',
        mealType: MealType.breakfast,
        servings: 2,
        ingredients: const <Ingredient>[],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () => showSlotPickerSheet(
                      context,
                      controller: controller,
                      dateKey: '2026-11-27',
                      mealType: MealType.breakfast,
                    ),
                    child: const Text('Pick Meal'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Pick Meal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('Add Breakfast'), findsOneWidget);
      expect(find.text('Berry Parfait'), findsOneWidget);

      await tester.tap(find.text('Berry Parfait'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(
        controller.mealForSlot('2026-11-27', MealType.breakfast)?.recipeId,
        isNotNull,
      );
    });

    testWidgets('validates empty quick meal name before adding', (
      WidgetTester tester,
    ) async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () => showSlotPickerSheet(
                      context,
                      controller: controller,
                      dateKey: '2026-11-27',
                      mealType: MealType.snack,
                    ),
                    child: const Text('Pick Meal'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Pick Meal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('Quick Meal'));
      await tester.pump();

      await tester.tap(find.text('Add to Plan'));
      await tester.pump();
      expect(find.text('Meal name is required'), findsOneWidget);
    });
  });
}
