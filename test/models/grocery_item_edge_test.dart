import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('GroceryItem edge cases', () {
    test('fromMap handles empty or missing contributions_json', () {
      final GroceryItem item = GroceryItem.fromMap(<String, Object?>{
        'id': 'g1',
        'week_start_key': '2026-11-23',
        'name': 'Salt',
        'normalized_name': 'salt',
        'quantity': 1,
        'unit': 'tsp',
        'normalized_unit': 'tsp',
        'category': 'pantry',
        'created_at': now.toIso8601String(),
      });
      expect(item.contributions, isEmpty);
      expect(item.isChecked, isFalse);
      expect(item.isManual, isFalse);
      expect(item.isEdited, isFalse);
    });

    test('aggregationKey differentiates empty unit from non-empty unit', () {
      final GroceryItem withUnit = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Lemon',
        normalizedName: 'lemon',
        quantity: 2,
        unit: 'pcs',
        normalizedUnit: 'pcs',
        category: GroceryCategory.produce,
        createdAt: now,
      );
      final GroceryItem withoutUnit = withUnit.copyWith(
        unit: '',
        normalizedUnit: '',
      );
      expect(withUnit.aggregationKey, 'lemon::pcs');
      expect(withoutUnit.aggregationKey, 'lemon::');
      expect(withUnit.aggregationKey, isNot(withoutUnit.aggregationKey));
    });

    test('equality distinguishes flags and contributions', () {
      final GroceryItem a = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Milk',
        normalizedName: 'milk',
        quantity: 1,
        unit: 'L',
        normalizedUnit: 'l',
        category: GroceryCategory.dairy,
        createdAt: now,
      );
      expect(a, isNot(a.copyWith(isChecked: true)));
      expect(a, isNot(a.copyWith(isManual: true)));
      expect(a, isNot(a.copyWith(isEdited: true)));
      expect(a, isNot(a.copyWith(category: GroceryCategory.other)));
    });
  });
}
