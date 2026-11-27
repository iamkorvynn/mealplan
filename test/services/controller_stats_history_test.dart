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

  group('MealPlanController stats history', () {
    test('reports zeroed stats initially', () {
      final PlanStats stats = controller.currentWeekStats;
      expect(stats.mealsPlannedThisWeek, 0);
      expect(stats.slotsFilledThisWeek, 0);
      expect(stats.distinctIngredientsThisWeek, 0);
      expect(stats.mostCookedRecipes, isEmpty);
      expect(stats.hasPlannedMeals, isFalse);
    });

    test('updates stats immediately when meals are added across weeks', () async {
      await controller.addPlannedMeal(
        dateKey: '2026-11-16',
        mealType: MealType.lunch,
        customTitle: 'Last week meal',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.lunch,
        customTitle: 'This week 1',
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-24',
        mealType: MealType.dinner,
        customTitle: 'This week 2',
      );

      final PlanStats stats = controller.currentWeekStats;
      expect(stats.mealsPlannedThisWeek, 2);
      expect(stats.weekOverWeekDelta, 1);
      expect(stats.hasPlannedMeals, isTrue);
    });

    test('mostCookedRecipes tracks across multiple weeks', () async {
      final Recipe oats = await controller.addRecipe(
        name: 'Overnight Oats',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Oats', quantity: 0.5, unit: 'cup'),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-16',
        mealType: MealType.breakfast,
        recipeId: oats.id,
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-23',
        mealType: MealType.breakfast,
        recipeId: oats.id,
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-24',
        mealType: MealType.breakfast,
        recipeId: oats.id,
      );

      expect(controller.currentWeekStats.mostCookedRecipes.single.count, 3);
      expect(
        controller.currentWeekStats.mostCookedRecipes.single.recipeName,
        'Overnight Oats',
      );
    });

    test('distinctIngredientsThisWeek reflects only selected week meals', () async {
      final Recipe r1 = await controller.addRecipe(
        name: 'Toast',
        mealType: MealType.breakfast,
        servings: 1,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Bread', quantity: 2, unit: 'slice'),
          Ingredient(name: 'Jam', quantity: 1, unit: 'tbsp'),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-16',
        mealType: MealType.breakfast,
        recipeId: r1.id,
      );
      expect(controller.currentWeekStats.distinctIngredientsThisWeek, 0);

      await controller.goToPreviousWeek();
      expect(controller.currentWeekStats.distinctIngredientsThisWeek, 2);
    });

    test('changing weekStartDay recomputes current week stats window', () async {
      // Sunday Nov 22 is in Mon-start previous week, but in Sun-start current week!
      await controller.addPlannedMeal(
        dateKey: '2026-11-22',
        mealType: MealType.dinner,
        customTitle: 'Sunday Roast',
      );
      expect(controller.currentWeekStats.mealsPlannedThisWeek, 0);

      await controller.updateSettings(
        controller.settings.copyWith(weekStartDay: DateTime.sunday),
      );
      expect(controller.currentWeekStats.mealsPlannedThisWeek, 1);
    });

    test('clearAllData resets weekOverWeekDelta and distinct ingredients to 0', () async {
      final Recipe rec = await controller.addRecipe(
        name: 'Soup',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(name: 'Carrot', quantity: 2, unit: 'pcs'),
        ],
      );
      await controller.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: rec.id,
      );
      await controller.clearAllData();

      final PlanStats stats = controller.currentWeekStats;
      expect(stats.mealsPlannedThisWeek, 0);
      expect(stats.distinctIngredientsThisWeek, 0);
      expect(stats.weekOverWeekDelta, 0);
    });

    test('weeklyTrend contains 6 entries ending on selectedWeekStartKey', () {
      final PlanStats stats = controller.currentWeekStats;
      expect(stats.weeklyTrend.length, 6);
      expect(stats.weeklyTrend.last.weekStartKey, controller.selectedWeekStartKey);
    });

    test('completionRatio matches slotsFilled / 28', () async {
      for (int i = 0; i < 7; i++) {
        await controller.addPlannedMeal(
          dateKey: '2026-11-${23 + i}',
          mealType: MealType.dinner,
          customTitle: 'Dinner $i',
        );
      }
      expect(controller.currentWeekStats.completionRatio, closeTo(0.25, 0.001));
    });
  });
}
