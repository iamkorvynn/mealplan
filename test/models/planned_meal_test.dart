import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/meal_type.dart';
import 'package:mealplan/models/planned_meal.dart';
import 'package:mealplan/models/recipe.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('PlannedMeal', () {
    test('isCustom is true when recipeId is null and false otherwise', () {
      final PlannedMeal custom = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.lunch,
        customTitle: 'Soup',
        createdAt: now,
      );
      final PlannedMeal linked = PlannedMeal(
        id: 'm2',
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: 'r1',
        createdAt: now,
      );
      expect(custom.isCustom, isTrue);
      expect(linked.isCustom, isFalse);
    });

    test('displayTitle resolves linked recipe name or customTitle fallback', () {
      final Recipe recipe = Recipe(
        id: 'r1',
        name: 'Pasta Primavera',
        mealType: MealType.dinner,
        createdAt: now,
        updatedAt: now,
      );
      final Map<String, Recipe> map = <String, Recipe>{'r1': recipe};

      final PlannedMeal linked = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: 'r1',
        createdAt: now,
      );
      final PlannedMeal missingRecipe = PlannedMeal(
        id: 'm2',
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: 'missing',
        customTitle: 'Fallback Meal',
        createdAt: now,
      );
      final PlannedMeal blankCustom = PlannedMeal(
        id: 'm3',
        dateKey: '2026-11-27',
        mealType: MealType.snack,
        customTitle: '   ',
        createdAt: now,
      );

      expect(linked.displayTitle(map), 'Pasta Primavera');
      expect(missingRecipe.displayTitle(map), 'Fallback Meal');
      expect(blankCustom.displayTitle(map), 'Quick Meal');
    });

    test('copyWith clears recipeId and customTitle when requested', () {
      final PlannedMeal meal = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: 'r1',
        customTitle: 'Old',
        createdAt: now,
      );
      final PlannedMeal updated = meal.copyWith(
        clearRecipeId: true,
        clearCustomTitle: true,
      );
      expect(updated.recipeId, isNull);
      expect(updated.customTitle, isNull);
    });

    test('toMap and fromMap roundtrip preserves equality', () {
      final PlannedMeal original = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.breakfast,
        customTitle: 'Eggs & Toast',
        notes: 'Soft boiled',
        servings: 3,
        createdAt: now,
      );
      final PlannedMeal restored = PlannedMeal.fromMap(original.toMap());
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
    });
  });
}
