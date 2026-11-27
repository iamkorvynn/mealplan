import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('GroceryItem helpers', () {
    test('formattedQuantity and mealCount reflect quantity, unit, and contributions', () {
      final GroceryItem item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Onion',
        normalizedName: 'onion',
        quantity: 2.5,
        unit: 'pcs',
        normalizedUnit: 'pcs',
        category: GroceryCategory.produce,
        contributions: const <GroceryContribution>[
          GroceryContribution(
            plannedMealId: 'm1',
            mealTitle: 'Soup',
            dateKey: '2026-11-24',
            mealType: MealType.lunch,
            quantity: 1,
            unit: 'pcs',
          ),
          GroceryContribution(
            plannedMealId: 'm2',
            mealTitle: 'Curry',
            dateKey: '2026-11-25',
            mealType: MealType.dinner,
            quantity: 1.5,
            unit: 'pcs',
          ),
        ],
        createdAt: now,
      );

      expect(item.formattedQuantity, '2.5 pcs');
      expect(item.mealCount, 2);
    });
  });
}
