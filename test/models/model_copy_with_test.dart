import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('Model copyWith immutability', () {
    test('Ingredient.copyWith preserves original when mutating name', () {
      const Ingredient a = Ingredient(name: 'Salt', quantity: 1, unit: 'tsp');
      final Ingredient b = a.copyWith(name: 'Pepper');
      expect(a.name, 'Salt');
      expect(b.name, 'Pepper');
    });

    test('Ingredient.copyWith preserves original when mutating category', () {
      const Ingredient a = Ingredient(name: 'Milk', quantity: 1, unit: 'cup');
      final Ingredient b = a.copyWith(category: GroceryCategory.dairy);
      expect(a.category, GroceryCategory.other);
      expect(b.category, GroceryCategory.dairy);
    });

    test('Recipe.copyWith preserves original when mutating name', () {
      final Recipe a = Recipe(
        id: 'r1',
        name: 'Soup',
        mealType: MealType.lunch,
        createdAt: now,
        updatedAt: now,
      );
      final Recipe b = a.copyWith(name: 'Hot Soup');
      expect(a.name, 'Soup');
      expect(b.name, 'Hot Soup');
    });

    test('Recipe.copyWith preserves original when toggling favorite', () {
      final Recipe a = Recipe(
        id: 'r1',
        name: 'Soup',
        mealType: MealType.lunch,
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      );
      final Recipe b = a.copyWith(isFavorite: true);
      expect(a.isFavorite, isFalse);
      expect(b.isFavorite, isTrue);
    });

    test('PlannedMeal.copyWith preserves original when moving dateKey', () {
      final PlannedMeal a = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-23',
        mealType: MealType.dinner,
        customTitle: 'Pasta',
        createdAt: now,
      );
      final PlannedMeal b = a.copyWith(dateKey: '2026-11-24');
      expect(a.dateKey, '2026-11-23');
      expect(b.dateKey, '2026-11-24');
    });

    test('PlannedMeal.copyWith preserves original when changing servings', () {
      final PlannedMeal a = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-23',
        mealType: MealType.dinner,
        servings: 2,
        createdAt: now,
      );
      final PlannedMeal b = a.copyWith(servings: 6);
      expect(a.servings, 2);
      expect(b.servings, 6);
    });

    test('GroceryItem.copyWith preserves original when toggling isChecked', () {
      final GroceryItem a = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Egg',
        normalizedName: 'egg',
        quantity: 6,
        unit: 'pcs',
        normalizedUnit: 'pcs',
        category: GroceryCategory.dairy,
        createdAt: now,
      );
      final GroceryItem b = a.copyWith(isChecked: true);
      expect(a.isChecked, isFalse);
      expect(b.isChecked, isTrue);
    });

    test('GroceryItem.copyWith preserves original when updating quantity', () {
      final GroceryItem a = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Egg',
        normalizedName: 'egg',
        quantity: 6,
        unit: 'pcs',
        normalizedUnit: 'pcs',
        category: GroceryCategory.dairy,
        createdAt: now,
      );
      final GroceryItem b = a.copyWith(quantity: 12, isEdited: true);
      expect(a.quantity, 6);
      expect(b.quantity, 12);
    });

    test('AppSettings.copyWith preserves original weekStartDay', () {
      const AppSettings a = AppSettings.defaults();
      final AppSettings b = a.copyWith(weekStartDay: DateTime.sunday);
      expect(a.weekStartDay, DateTime.monday);
      expect(b.weekStartDay, DateTime.sunday);
    });

    test('AppSettings.copyWith preserves original themeMode', () {
      const AppSettings a = AppSettings.defaults();
      final AppSettings b = a.copyWith(themeMode: AppThemeMode.dark);
      expect(a.themeMode, AppThemeMode.system);
      expect(b.themeMode, AppThemeMode.dark);
    });
  });
}
