import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  Recipe baseRecipe() => Recipe(
        id: 'r1',
        name: 'Pasta',
        mealType: MealType.dinner,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(id: 'i1', name: 'Penne', quantity: 200, unit: 'g'),
          Ingredient(id: 'i2', name: 'Salt', quantity: 1, unit: 'tsp'),
        ],
        createdAt: now,
        updatedAt: now,
      );

  group('Recipe equality and edge cases', () {
    test('detects differences in ingredient order', () {
      final Recipe a = baseRecipe();
      final Recipe b = a.copyWith(
        ingredients: a.ingredients.reversed.toList(),
      );
      expect(a, isNot(b));
    });

    test('detects differences in favorite flag, notes, and servings', () {
      final Recipe a = baseRecipe();
      expect(a, isNot(a.copyWith(isFavorite: true)));
      expect(a, isNot(a.copyWith(notes: 'Extra garlic')));
      expect(a, isNot(a.copyWith(servings: 4)));
      expect(a, isNot(a.copyWith(mealType: MealType.lunch)));
    });

    test('identical instances and copied identical instances match hashCode', () {
      final Recipe a = baseRecipe();
      final Recipe b = baseRecipe();
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
