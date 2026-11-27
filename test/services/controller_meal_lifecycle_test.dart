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

  group('MealPlanController planned meal lifecycle', () {
    test('updates recipe planned meal servings and rescales grocery list', () async {
      final Recipe rec = await controller.addRecipe(
        name: 'Pasta',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Pasta',
            quantity: 200,
            unit: 'g',
            category: GroceryCategory.pantry,
          ),
        ],
      );
      final PlannedMeal meal = await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: rec.id,
        servings: 2,
      );
      expect(controller.groceryItems.single.quantity, 200);

      await controller.updatePlannedMeal(meal.copyWith(servings: 5));
      expect(controller.groceryItems.single.quantity, 500);
    });

    test('preserves grocery check state when updating unrelated meal in same week', () async {
      final Recipe rec = await controller.addRecipe(
        name: 'Salad',
        mealType: MealType.lunch,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Tomato',
            quantity: 2,
            unit: 'pcs',
            category: GroceryCategory.produce,
          ),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-25',
        mealType: MealType.lunch,
        recipeId: rec.id,
      );
      await controller.toggleGroceryItemChecked(controller.groceryItems.single);
      expect(controller.groceryItems.single.isChecked, isTrue);

      await controller.addPlannedMeal(
        dateKey: '2026-11-26',
        mealType: MealType.breakfast,
        customTitle: 'Coffee & Toast',
      );
      expect(controller.groceryItems.single.isChecked, isTrue);
    });

    test('moving a meal into an empty slot frees the source slot', () async {
      final PlannedMeal meal = await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.breakfast,
        customTitle: 'Bagel',
      );
      await controller.movePlannedMeal(
        meal: meal,
        targetDateKey: '2026-11-29',
        targetMealType: MealType.snack,
      );
      expect(controller.mealForSlot('2026-11-23', MealType.breakfast), isNull);
      expect(
        controller.mealForSlot('2026-11-29', MealType.snack)?.customTitle,
        'Bagel',
      );
    });

    test('saveCustomMealAsRecipe ignores already-linked recipe meals', () async {
      final Recipe rec = await controller.addRecipe(
        name: 'Omelette',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: const <Ingredient>[],
      );
      final PlannedMeal linked = await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.breakfast,
        recipeId: rec.id,
      );
      final Recipe? result = await controller.saveCustomMealAsRecipe(linked);
      expect(result?.id, rec.id);
      expect(controller.recipes.length, 1);
    });

    test('saveCustomMealAsRecipe returns null for blank custom title', () async {
      final PlannedMeal blank = await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.snack,
        customTitle: '   ',
      );
      final Recipe? result = await controller.saveCustomMealAsRecipe(blank);
      expect(result, isNull);
      expect(controller.recipes, isEmpty);
    });

    test('copyWeekPlan returns 0 when source week has no meals', () async {
      final int copied = await controller.copyWeekPlan(
        sourceWeekStart: DateTime(2026, 11, 16),
        targetWeekStart: DateTime(2026, 11, 23),
      );
      expect(copied, 0);
    });

    test('clearWeekPlan returns 0 when target week has no meals', () async {
      final int cleared = await controller.clearWeekPlan(
        DateTime(2026, 11, 23),
      );
      expect(cleared, 0);
    });

    test('today and todayKey reflect injected clock date', () {
      expect(controller.today, DateTime(2026, 11, 27));
      expect(controller.todayKey, '2026-11-27');
    });
  });
}
