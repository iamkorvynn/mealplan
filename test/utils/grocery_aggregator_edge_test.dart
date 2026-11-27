import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/utils/grocery_aggregator.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('GroceryAggregator edge cases', () {
    test('skips blank ingredient names and missing recipe references', () {
      final Recipe rec = Recipe(
        id: 'r1',
        name: 'Test',
        mealType: MealType.lunch,
        ingredients: const <Ingredient>[
          Ingredient(name: '   ', quantity: 1, unit: 'pcs'),
          Ingredient(name: 'Garlic', quantity: 2, unit: 'clove'),
        ],
        createdAt: now,
        updatedAt: now,
      );

      final List<GroceryItem> result = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-24',
            mealType: MealType.lunch,
            recipeId: 'missing_id',
            createdAt: now,
          ),
          PlannedMeal(
            id: 'm2',
            dateKey: '2026-11-24',
            mealType: MealType.dinner,
            recipeId: 'r1',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': rec},
        now: now,
      );

      expect(result.length, 1);
      expect(result.single.normalizedName, 'garlic');
      expect(result.single.category, GroceryCategory.produce);
    });

    test('upgrades bucket category from other when later meal specifies a category', () {
      final Recipe r1 = Recipe(
        id: 'r1',
        name: 'Dish A',
        mealType: MealType.lunch,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Special Spice',
            quantity: 1,
            unit: 'tsp',
            category: GroceryCategory.other,
          ),
        ],
        createdAt: now,
        updatedAt: now,
      );
      final Recipe r2 = Recipe(
        id: 'r2',
        name: 'Dish B',
        mealType: MealType.dinner,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'special spice',
            quantity: 2,
            unit: 'tsp',
            category: GroceryCategory.pantry,
          ),
        ],
        createdAt: now,
        updatedAt: now,
      );

      final List<GroceryItem> result = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-24',
            mealType: MealType.lunch,
            recipeId: 'r1',
            createdAt: now,
          ),
          PlannedMeal(
            id: 'm2',
            dateKey: '2026-11-25',
            mealType: MealType.dinner,
            recipeId: 'r2',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r1, 'r2': r2},
        now: now,
      );

      expect(result.single.quantity, 3);
      expect(result.single.category, GroceryCategory.pantry);
    });
  });
}
