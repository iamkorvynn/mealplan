import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  group('MealPlanController.clearWeekPlan', () {
    test('clears only the targeted week and updates grocery items', () async {
      final MealPlanController controller = MealPlanController(
        repository: InMemoryMealPlanRepository(),
        reminderScheduler: NoOpReminderScheduler(),
        clock: () => DateTime(2026, 11, 27, 9, 0),
      );
      await controller.load();

      final Recipe rec = await controller.addRecipe(
        name: 'Salad',
        mealType: MealType.lunch,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Lettuce', quantity: 1, unit: 'head'),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-24',
        mealType: MealType.lunch,
        recipeId: rec.id,
      );
      await controller.addPlannedMeal(
        dateKey: '2026-12-01',
        mealType: MealType.lunch,
        recipeId: rec.id,
      );

      expect(controller.selectedWeekMeals.length, 1);
      expect(controller.groceryItems.length, 1);

      final int cleared = await controller.clearWeekPlan(
        controller.selectedWeekStart,
      );
      expect(cleared, 1);
      expect(controller.selectedWeekMeals, isEmpty);
      expect(controller.groceryItems, isEmpty);
      expect(controller.plannedMeals.length, 1);
    });
  });
}
