import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_category.dart';
import 'package:mealplan/models/grocery_contribution.dart';
import 'package:mealplan/models/grocery_item.dart';
import 'package:mealplan/models/meal_type.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 10, 0);

  group('GroceryItem', () {
    test('aggregationKey combines normalizedName and normalizedUnit', () {
      final GroceryItem item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Tomato',
        normalizedName: 'tomato',
        quantity: 3,
        unit: 'pcs',
        normalizedUnit: 'pcs',
        category: GroceryCategory.produce,
        createdAt: now,
      );
      expect(item.aggregationKey, 'tomato::pcs');
    });

    test('toMap and fromMap roundtrip preserves contributions JSON', () {
      final GroceryItem original = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Garlic',
        normalizedName: 'garlic',
        quantity: 4,
        unit: 'clove',
        normalizedUnit: 'clove',
        category: GroceryCategory.produce,
        isChecked: true,
        isManual: false,
        isEdited: true,
        contributions: const <GroceryContribution>[
          GroceryContribution(
            plannedMealId: 'm1',
            mealTitle: 'Pasta',
            dateKey: '2026-11-24',
            mealType: MealType.dinner,
            quantity: 2,
            unit: 'clove',
          ),
          GroceryContribution(
            plannedMealId: 'm2',
            mealTitle: 'Stir Fry',
            dateKey: '2026-11-25',
            mealType: MealType.lunch,
            quantity: 2,
            unit: 'clove',
          ),
        ],
        createdAt: now,
      );

      final Map<String, Object?> map = original.toMap();
      final GroceryItem restored = GroceryItem.fromMap(map);
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
      expect(restored.contributions.length, 2);
    });

    test('copyWith updates check state and edited quantity cleanly', () {
      final GroceryItem item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Rice',
        normalizedName: 'rice',
        quantity: 2,
        unit: 'cup',
        normalizedUnit: 'cup',
        category: GroceryCategory.pantry,
        createdAt: now,
      );
      final GroceryItem checked = item.copyWith(isChecked: true, quantity: 3);
      expect(checked.isChecked, isTrue);
      expect(checked.quantity, 3);
      expect(checked.name, 'Rice');
    });
  });
}
