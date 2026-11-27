import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/utils/grocery_aggregator.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 8, 0);

  Recipe makeRecipe({
    required String id,
    required String name,
    int servings = 2,
    required List<Ingredient> ingredients,
  }) {
    return Recipe(
      id: id,
      name: name,
      mealType: MealType.dinner,
      servings: servings,
      ingredients: ingredients,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('GroceryAggregator.aggregateFromMeals', () {
    test('returns empty list when no meals or only custom meals exist', () {
      final List<GroceryItem> empty = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-24',
            mealType: MealType.lunch,
            customTitle: 'Leftovers',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{},
        now: now,
      );
      expect(empty, isEmpty);
    });

    test('normalizes names and sums quantities when units match', () {
      final Recipe r1 = makeRecipe(
        id: 'r1',
        name: 'Tomato Soup',
        ingredients: const <Ingredient>[
          Ingredient(
            name: '  Tomato ',
            quantity: 3,
            unit: 'Pcs',
            category: GroceryCategory.produce,
          ),
        ],
      );
      final Recipe r2 = makeRecipe(
        id: 'r2',
        name: 'Salad',
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'tomato',
            quantity: 2,
            unit: ' pcs ',
            category: GroceryCategory.produce,
          ),
        ],
      );

      final List<GroceryItem> result = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-24',
            mealType: MealType.lunch,
            recipeId: 'r1',
            servings: 2,
            createdAt: now,
          ),
          PlannedMeal(
            id: 'm2',
            dateKey: '2026-11-25',
            mealType: MealType.dinner,
            recipeId: 'r2',
            servings: 2,
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r1, 'r2': r2},
        now: now,
      );

      expect(result.length, 1);
      expect(result.first.quantity, 5);
      expect(result.first.contributions.length, 2);
      expect(result.first.contributions[0].mealTitle, 'Tomato Soup');
      expect(result.first.contributions[1].mealTitle, 'Salad');
    });

    test('keeps separate lines when ingredient matches but units differ', () {
      final Recipe r1 = makeRecipe(
        id: 'r1',
        name: 'Pancakes',
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Flour',
            quantity: 2,
            unit: 'cup',
            category: GroceryCategory.pantry,
          ),
        ],
      );
      final Recipe r2 = makeRecipe(
        id: 'r2',
        name: 'Flatbread',
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'flour',
            quantity: 250,
            unit: 'g',
            category: GroceryCategory.pantry,
          ),
        ],
      );

      final List<GroceryItem> result = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-24',
            mealType: MealType.breakfast,
            recipeId: 'r1',
            servings: 2,
            createdAt: now,
          ),
          PlannedMeal(
            id: 'm2',
            dateKey: '2026-11-25',
            mealType: MealType.dinner,
            recipeId: 'r2',
            servings: 2,
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r1, 'r2': r2},
        now: now,
      );

      expect(result.length, 2);
      expect(result.map((GroceryItem i) => i.normalizedUnit), <String>[
        'cup',
        'g',
      ]);
      expect(result[0].quantity, 2);
      expect(result[1].quantity, 250);
    });

    test('scales ingredient quantities based on planned meal servings', () {
      final Recipe r1 = makeRecipe(
        id: 'r1',
        name: 'Pasta',
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Spaghetti',
            quantity: 200,
            unit: 'g',
            category: GroceryCategory.pantry,
          ),
        ],
      );

      final List<GroceryItem> result = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-24',
            mealType: MealType.dinner,
            recipeId: 'r1',
            servings: 6,
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r1},
        now: now,
      );

      expect(result.single.quantity, 600);
      expect(result.single.contributions.single.quantity, 600);
    });

    test('auto-guesses category when ingredient category is other', () {
      final Recipe r1 = makeRecipe(
        id: 'r1',
        name: 'Omelette',
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Milk',
            quantity: 1,
            unit: 'cup',
            category: GroceryCategory.other,
          ),
        ],
      );
      final List<GroceryItem> result = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-24',
            mealType: MealType.breakfast,
            recipeId: 'r1',
            servings: 2,
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r1},
        now: now,
      );
      expect(result.single.category, GroceryCategory.dairy);
    });

    test('sorts output by category aisle sortOrder then name', () {
      final Recipe r1 = makeRecipe(
        id: 'r1',
        name: 'Mix',
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Rice',
            quantity: 1,
            unit: 'cup',
            category: GroceryCategory.pantry,
          ),
          Ingredient(
            name: 'Apple',
            quantity: 2,
            unit: 'pcs',
            category: GroceryCategory.produce,
          ),
          Ingredient(
            name: 'Chicken',
            quantity: 300,
            unit: 'g',
            category: GroceryCategory.meat,
          ),
        ],
      );
      final List<GroceryItem> result = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-24',
            mealType: MealType.dinner,
            recipeId: 'r1',
            servings: 2,
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r1},
        now: now,
      );
      expect(result.map((GroceryItem i) => i.category).toList(), <GroceryCategory>[
        GroceryCategory.produce,
        GroceryCategory.meat,
        GroceryCategory.pantry,
      ]);
    });
  });

  group('GroceryAggregator.mergeWithExisting', () {
    test('preserves manual items, checked states, and edited quantities', () {
      final GroceryItem freshMilk = GroceryItem(
        id: 'new_1',
        weekStartKey: '2026-11-23',
        name: 'Milk',
        normalizedName: 'milk',
        quantity: 2,
        unit: 'cup',
        normalizedUnit: 'cup',
        category: GroceryCategory.dairy,
        createdAt: now,
      );
      final GroceryItem oldMilk = GroceryItem(
        id: 'old_1',
        weekStartKey: '2026-11-23',
        name: 'Milk',
        normalizedName: 'milk',
        quantity: 5,
        unit: 'cup',
        normalizedUnit: 'cup',
        category: GroceryCategory.dairy,
        isChecked: true,
        isEdited: true,
        createdAt: now,
      );
      final GroceryItem manualSoap = GroceryItem(
        id: 'man_1',
        weekStartKey: '2026-11-23',
        name: 'Dish Soap',
        normalizedName: 'dish soap',
        quantity: 1,
        unit: 'bottle',
        normalizedUnit: 'bottle',
        category: GroceryCategory.other,
        isManual: true,
        createdAt: now,
      );

      final List<GroceryItem> merged = GroceryAggregator.mergeWithExisting(
        generated: <GroceryItem>[freshMilk],
        existing: <GroceryItem>[oldMilk, manualSoap],
        preserveEdits: true,
      );

      expect(merged.length, 2);
      expect(merged[0].id, 'old_1');
      expect(merged[0].isChecked, isTrue);
      expect(merged[0].quantity, 5);
      expect(merged[1].id, 'man_1');
      expect(merged[1].isManual, isTrue);
    });

    test('resets edited quantities when preserveEdits is false', () {
      final GroceryItem freshMilk = GroceryItem(
        id: 'new_1',
        weekStartKey: '2026-11-23',
        name: 'Milk',
        normalizedName: 'milk',
        quantity: 2,
        unit: 'cup',
        normalizedUnit: 'cup',
        category: GroceryCategory.dairy,
        createdAt: now,
      );
      final GroceryItem oldMilk = freshMilk.copyWith(
        id: 'old_1',
        quantity: 9,
        isEdited: true,
        isChecked: true,
      );

      final List<GroceryItem> merged = GroceryAggregator.mergeWithExisting(
        generated: <GroceryItem>[freshMilk],
        existing: <GroceryItem>[oldMilk],
        preserveEdits: false,
      );
      expect(merged.single.quantity, 2);
      expect(merged.single.isEdited, isFalse);
      expect(merged.single.isChecked, isTrue);
    });
  });
}
