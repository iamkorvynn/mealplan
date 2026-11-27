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

  group('MealPlanController filtering and ordering', () {
    test('filterRecipes matches ingredient names and combines filters', () async {
      await controller.addRecipe(
        name: 'Green Bowl',
        mealType: MealType.lunch,
        servings: 2,
        isFavorite: true,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Spinach', quantity: 100, unit: 'g'),
        ],
      );
      await controller.addRecipe(
        name: 'Spinach Pasta',
        mealType: MealType.dinner,
        servings: 2,
        isFavorite: false,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Spinach', quantity: 50, unit: 'g'),
        ],
      );

      expect(controller.filterRecipes(query: 'spinach').length, 2);
      expect(
        controller
            .filterRecipes(
              query: 'spinach',
              mealType: MealType.lunch,
              favoritesOnly: true,
            )
            .single
            .name,
        'Green Bowl',
      );
    });

    test('mealsForDate sorts meals chronologically by MealType.sortOrder', () async {
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        customTitle: 'Dinner Meal',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.breakfast,
        customTitle: 'Breakfast Meal',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.lunch,
        customTitle: 'Lunch Meal',
      );

      final List<PlannedMeal> dayMeals = controller.mealsForDate('2026-11-27');
      expect(dayMeals.map((PlannedMeal m) => m.mealType).toList(), <MealType>[
        MealType.breakfast,
        MealType.lunch,
        MealType.dinner,
      ]);
    });

    test('mealsForSlot returns all meals matching dateKey and slot', () async {
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.snack,
        customTitle: 'Almonds',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.snack,
        customTitle: 'Apple',
      );
      expect(controller.mealsForSlot('2026-11-27', MealType.snack).length, 2);
    });

    test('addPlannedMeal defaults servings to settings.defaultServings for custom meal', () async {
      await controller.updateSettings(
        controller.settings.copyWith(defaultServings: 5),
      );
      final PlannedMeal custom = await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.lunch,
        customTitle: 'Custom Soup',
      );
      expect(custom.servings, 5);
    });
  });
}
