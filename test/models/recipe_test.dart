import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/models/ingredient.dart';
import 'package:mealplan/models/meal_type.dart';
import 'package:mealplan/models/recipe.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 8, 30);

  Recipe buildSample() {
    return Recipe(
      id: 'rec_1',
      name: 'Oatmeal',
      mealType: MealType.breakfast,
      prepTimeMinutes: 10,
      servings: 2,
      ingredients: const <Ingredient>[
        Ingredient(
          id: 'i1',
          name: 'Oats',
          quantity: 1,
          unit: 'cup',
          category: GroceryCategory.pantry,
        ),
        Ingredient(
          id: 'i2',
          name: 'Milk',
          quantity: 2,
          unit: 'cup',
          category: GroceryCategory.dairy,
        ),
      ],
      notes: 'Simmer 5 mins',
      isFavorite: true,
      createdAt: now,
      updatedAt: now,
    );
  }

  group('Recipe', () {
    test('scaledIngredients returns original list when servings match', () {
      final Recipe recipe = buildSample();
      final List<Ingredient> scaled = recipe.scaledIngredients(2);
      expect(scaled[0].quantity, 1);
      expect(scaled[1].quantity, 2);
    });

    test('scaledIngredients scales proportionally for target servings', () {
      final Recipe recipe = buildSample();
      final List<Ingredient> scaled = recipe.scaledIngredients(4);
      expect(scaled[0].quantity, 2);
      expect(scaled[1].quantity, 4);

      final List<Ingredient> halved = recipe.scaledIngredients(1);
      expect(halved[0].quantity, 0.5);
      expect(halved[1].quantity, 1.0);
    });

    test('scaledIngredients guards against zero or negative servings', () {
      final Recipe recipe = buildSample();
      expect(recipe.scaledIngredients(0), recipe.ingredients);
      expect(recipe.scaledIngredients(-2), recipe.ingredients);
      final Recipe zeroServingRecipe = recipe.copyWith(servings: 0);
      expect(zeroServingRecipe.scaledIngredients(4), recipe.ingredients);
    });

    test('copyWith supports clearing prepTimeMinutes', () {
      final Recipe recipe = buildSample();
      final Recipe cleared = recipe.copyWith(clearPrepTime: true);
      expect(cleared.prepTimeMinutes, isNull);
      expect(cleared.name, 'Oatmeal');
    });

    test('toMap and fromMap roundtrip preserves fields and equality', () {
      final Recipe original = buildSample();
      final Map<String, Object?> map = original.toMap();
      expect(map['is_favorite'], 1);
      expect(map['meal_type'], 'breakfast');

      final Recipe restored = Recipe.fromMap(
        map,
        ingredients: original.ingredients,
      );
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
    });
  });
}
