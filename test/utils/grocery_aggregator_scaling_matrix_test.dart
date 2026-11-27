import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/utils/grocery_aggregator.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  Recipe makeRec(String id, String name, int servings, List<Ingredient> ings) =>
      Recipe(
        id: id,
        name: name,
        mealType: MealType.dinner,
        servings: servings,
        ingredients: ings,
        createdAt: now,
        updatedAt: now,
      );

  group('GroceryAggregator scaling and unit separation matrix', () {
    for (int targetServings = 1; targetServings <= 6; targetServings++) {
      test('scales 2-serving recipe accurately to $targetServings servings', () {
        final Recipe r = makeRec('r1', 'Rice', 2, const <Ingredient>[
          Ingredient(
            name: 'Rice',
            quantity: 100,
            unit: 'g',
            category: GroceryCategory.pantry,
          ),
        ]);
        final List<GroceryItem> res = GroceryAggregator.aggregateFromMeals(
          weekStartKey: '2026-11-23',
          meals: <PlannedMeal>[
            PlannedMeal(
              id: 'm1',
              dateKey: '2026-11-24',
              mealType: MealType.dinner,
              recipeId: 'r1',
              servings: targetServings,
              createdAt: now,
            ),
          ],
          recipesById: <String, Recipe>{'r1': r},
          now: now,
        );
        expect(res.single.quantity, 50.0 * targetServings);
      });
    }

    test('keeps 3 distinct units of butter as 3 separate lines', () {
      final Recipe r1 = makeRec('r1', 'A', 2, const <Ingredient>[
        Ingredient(name: 'Butter', quantity: 2, unit: 'tbsp'),
      ]);
      final Recipe r2 = makeRec('r2', 'B', 2, const <Ingredient>[
        Ingredient(name: 'butter', quantity: 50, unit: 'g'),
      ]);
      final Recipe r3 = makeRec('r3', 'C', 2, const <Ingredient>[
        Ingredient(name: '  BUTTER ', quantity: 1, unit: 'cup'),
      ]);

      final List<GroceryItem> res = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-23',
            mealType: MealType.breakfast,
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
            recipeId: 'r3',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r1, 'r2': r2, 'r3': r3},
        now: now,
      );
      expect(res.length, 3);
      expect(
        res.map((GroceryItem i) => i.normalizedUnit).toSet(),
        <String>{'tbsp', 'g', 'cup'},
      );
    });

    test('combines 3 meals sharing identical ingredient and unit', () {
      final Recipe r = makeRec('r1', 'Omelette', 2, const <Ingredient>[
        Ingredient(
          name: 'Eggs',
          quantity: 2,
          unit: 'pcs',
          category: GroceryCategory.dairy,
        ),
      ]);
      final List<GroceryItem> res = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-23',
            mealType: MealType.breakfast,
            recipeId: 'r1',
            servings: 2,
            createdAt: now,
          ),
          PlannedMeal(
            id: 'm2',
            dateKey: '2026-11-24',
            mealType: MealType.breakfast,
            recipeId: 'r1',
            servings: 4,
            createdAt: now,
          ),
          PlannedMeal(
            id: 'm3',
            dateKey: '2026-11-25',
            mealType: MealType.breakfast,
            recipeId: 'r1',
            servings: 1,
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r},
        now: now,
      );
      // 2 + 4 + 1 = 7
      expect(res.single.quantity, 7);
      expect(res.single.contributions.length, 3);
    });

    test('sorts items alphabetically within the same grocery category', () {
      final Recipe r = makeRec('r1', 'Stir Fry', 2, const <Ingredient>[
        Ingredient(
          name: 'Zucchini',
          quantity: 1,
          unit: 'pcs',
          category: GroceryCategory.produce,
        ),
        Ingredient(
          name: 'Asparagus',
          quantity: 1,
          unit: 'bunch',
          category: GroceryCategory.produce,
        ),
      ]);
      final List<GroceryItem> res = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-23',
            mealType: MealType.dinner,
            recipeId: 'r1',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r},
        now: now,
      );
      expect(res[0].normalizedName, 'asparagus');
      expect(res[1].normalizedName, 'zucchini');
    });

    test('sorts identical names by normalizedUnit when units differ', () {
      final Recipe r = makeRec('r1', 'Bake', 2, const <Ingredient>[
        Ingredient(
          name: 'Sugar',
          quantity: 100,
          unit: 'g',
          category: GroceryCategory.pantry,
        ),
        Ingredient(
          name: 'Sugar',
          quantity: 1,
          unit: 'cup',
          category: GroceryCategory.pantry,
        ),
      ]);
      final List<GroceryItem> res = GroceryAggregator.aggregateFromMeals(
        weekStartKey: '2026-11-23',
        meals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-23',
            mealType: MealType.snack,
            recipeId: 'r1',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r},
        now: now,
      );
      expect(res[0].normalizedUnit, 'cup');
      expect(res[1].normalizedUnit, 'g');
    });
  });
}
