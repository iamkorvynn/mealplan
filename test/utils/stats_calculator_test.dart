import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/utils/stats_calculator.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);
  final DateTime weekStart = DateTime(2026, 11, 23);

  Recipe buildRecipe(String id, String name, List<String> ingNames) {
    return Recipe(
      id: id,
      name: name,
      mealType: MealType.dinner,
      ingredients: ingNames
          .map(
            (String n) => Ingredient(
              name: n,
              quantity: 1,
              unit: 'pcs',
              category: GroceryCategory.produce,
            ),
          )
          .toList(),
      createdAt: now,
      updatedAt: now,
    );
  }

  group('StatsCalculator', () {
    test('returns zeroed stats when no meals are planned', () {
      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: weekStart,
        allPlannedMeals: <PlannedMeal>[],
        recipesById: <String, Recipe>{},
        trendWeeks: 4,
      );

      expect(stats.weekStartKey, '2026-11-23');
      expect(stats.mealsPlannedThisWeek, 0);
      expect(stats.slotsFilledThisWeek, 0);
      expect(stats.totalSlotsThisWeek, 28);
      expect(stats.completionRatio, 0.0);
      expect(stats.distinctIngredientsThisWeek, 0);
      expect(stats.mostCookedRecipes, isEmpty);
      expect(stats.weeklyTrend.length, 4);
    });

    test('computes distinct ingredients, slots filled, and top recipes', () {
      final Recipe r1 = buildRecipe('r1', 'Tacos', <String>['Tomato', 'Onion']);
      final Recipe r2 = buildRecipe('r2', 'Salsa', <String>['  tomato ', 'Garlic']);

      final List<PlannedMeal> meals = <PlannedMeal>[
        PlannedMeal(
          id: 'm1',
          dateKey: '2026-11-23',
          mealType: MealType.dinner,
          recipeId: 'r1',
          createdAt: now,
        ),
        PlannedMeal(
          id: 'm2',
          dateKey: '2026-11-24',
          mealType: MealType.lunch,
          recipeId: 'r2',
          createdAt: now,
        ),
        PlannedMeal(
          id: 'm3',
          dateKey: '2026-11-25',
          mealType: MealType.dinner,
          recipeId: 'r1',
          createdAt: now,
        ),
        // Custom meal does not enter mostCookedRecipes
        PlannedMeal(
          id: 'm4',
          dateKey: '2026-11-25',
          mealType: MealType.snack,
          customTitle: 'Fruit',
          createdAt: now,
        ),
        // Prior week meal
        PlannedMeal(
          id: 'm5',
          dateKey: '2026-11-17',
          mealType: MealType.dinner,
          recipeId: 'r1',
          createdAt: now,
        ),
      ];

      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: weekStart,
        allPlannedMeals: meals,
        recipesById: <String, Recipe>{'r1': r1, 'r2': r2},
        trendWeeks: 3,
      );

      expect(stats.mealsPlannedThisWeek, 4);
      expect(stats.slotsFilledThisWeek, 4);
      // Tomato, Onion, Garlic -> 3 distinct normalized ingredients
      expect(stats.distinctIngredientsThisWeek, 3);
      expect(stats.mostCookedRecipes.length, 2);
      expect(stats.mostCookedRecipes[0].recipeId, 'r1');
      expect(stats.mostCookedRecipes[0].count, 3);
      expect(stats.mostCookedRecipes[1].recipeId, 'r2');
      expect(stats.mostCookedRecipes[1].count, 1);

      expect(stats.weeklyTrend.length, 3);
      expect(stats.weeklyTrend[0].mealCount, 0);
      expect(stats.weeklyTrend[1].mealCount, 1);
      expect(stats.weeklyTrend[2].mealCount, 4);
    });
  });
}
