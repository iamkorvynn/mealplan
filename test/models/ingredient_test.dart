import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/models/ingredient.dart';

void main() {
  group('Ingredient', () {
    test('defaults category to GroceryCategory.other', () {
      const Ingredient ing = Ingredient(
        name: 'Salt',
        quantity: 1,
        unit: 'tsp',
      );
      expect(ing.id, isNull);
      expect(ing.category, GroceryCategory.other);
    });

    test('scaled multiplies quantity while keeping other fields intact', () {
      const Ingredient ing = Ingredient(
        id: 'ing_1',
        name: 'Tomato',
        quantity: 2.5,
        unit: 'pcs',
        category: GroceryCategory.produce,
      );
      final Ingredient doubled = ing.scaled(2.0);
      expect(doubled.id, 'ing_1');
      expect(doubled.name, 'Tomato');
      expect(doubled.quantity, 5.0);
      expect(doubled.unit, 'pcs');
      expect(doubled.category, GroceryCategory.produce);
    });

    test('copyWith updates only specified properties', () {
      const Ingredient original = Ingredient(
        id: 'ing_1',
        name: 'Milk',
        quantity: 1,
        unit: 'cup',
        category: GroceryCategory.dairy,
      );
      final Ingredient updated = original.copyWith(quantity: 2, unit: 'L');
      expect(updated.id, 'ing_1');
      expect(updated.name, 'Milk');
      expect(updated.quantity, 2);
      expect(updated.unit, 'L');
      expect(updated.category, GroceryCategory.dairy);
    });

    test('toMap and fromMap roundtrip preserves all fields', () {
      const Ingredient original = Ingredient(
        id: 'ing_42',
        name: 'Chicken Breast',
        quantity: 450,
        unit: 'g',
        category: GroceryCategory.meat,
      );
      final Map<String, Object?> map = original.toMap(
        recipeId: 'rec_1',
        sortOrder: 3,
      );
      expect(map['recipe_id'], 'rec_1');
      expect(map['sort_order'], 3);

      final Ingredient restored = Ingredient.fromMap(map);
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
    });

    test('fromMap handles missing optional fields gracefully', () {
      final Ingredient restored = Ingredient.fromMap(<String, Object?>{});
      expect(restored.id, isNull);
      expect(restored.name, '');
      expect(restored.quantity, 1.0);
      expect(restored.unit, '');
      expect(restored.category, GroceryCategory.other);
    });
  });
}
