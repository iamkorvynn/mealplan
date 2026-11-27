import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/in_memory_meal_plan_repository.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';

void main() {
  late MealPlanController controller;

  setUp(() async {
    controller = MealPlanController(
      repository: InMemoryMealPlanRepository(),
      reminderScheduler: NoOpReminderScheduler(),
      clock: () => DateTime(2026, 11, 27, 9, 0),
    );
    await controller.load();
  });

  group('MealPlanController.copyWeekPlan', () {
    test('copies meals from previous week preserving day offsets and syncing groceries', () async {
      final Recipe chili = await controller.addRecipe(
        name: 'Bean Chili',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Beans',
            quantity: 2,
            unit: 'can',
            category: GroceryCategory.pantry,
          ),
        ],
      );

      // Plan on Monday (2026-11-16) and Wednesday (2026-11-18) of previous week
      await controller.addPlannedMeal(
        dateKey: '2026-11-16',
        mealType: MealType.dinner,
        recipeId: chili.id,
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-18',
        mealType: MealType.lunch,
        customTitle: 'Soup',
      );

      final int copied = await controller.copyWeekPlan(
        sourceWeekStart: DateTime(2026, 11, 16),
        targetWeekStart: DateTime(2026, 11, 23),
      );

      expect(copied, 2);
      expect(
        controller.mealForSlot('2026-11-23', MealType.dinner)?.recipeId,
        chili.id,
      );
      expect(
        controller.mealForSlot('2026-11-25', MealType.lunch)?.customTitle,
        'Soup',
      );
      expect(controller.groceryItems.single.normalizedName, 'beans');
    });

    test('skips occupied slots unless overwrite is true', () async {
      await controller.addPlannedMeal(
        dateKey: '2026-11-16',
        mealType: MealType.breakfast,
        customTitle: 'Oats',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.breakfast,
        customTitle: 'Existing Pancakes',
      );

      final int skipped = await controller.copyWeekPlan(
        sourceWeekStart: DateTime(2026, 11, 16),
        targetWeekStart: DateTime(2026, 11, 23),
        overwrite: false,
      );
      expect(skipped, 0);
      expect(
        controller.mealForSlot('2026-11-23', MealType.breakfast)?.customTitle,
        'Existing Pancakes',
      );

      final int overwritten = await controller.copyWeekPlan(
        sourceWeekStart: DateTime(2026, 11, 16),
        targetWeekStart: DateTime(2026, 11, 23),
        overwrite: true,
      );
      expect(overwritten, 1);
      expect(
        controller.mealForSlot('2026-11-23', MealType.breakfast)?.customTitle,
        'Oats',
      );
    });
  });
}
