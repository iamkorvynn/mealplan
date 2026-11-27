import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/utils/grocery_aggregator.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('GroceryAggregator merge edge cases', () {
    test('retains manual items even when generated list becomes empty', () {
      final GroceryItem manual = GroceryItem(
        id: 'man_1',
        weekStartKey: '2026-11-23',
        name: 'Coffee Beans',
        normalizedName: 'coffee beans',
        quantity: 1,
        unit: 'bag',
        normalizedUnit: 'bag',
        category: GroceryCategory.pantry,
        isManual: true,
        isChecked: true,
        createdAt: now,
      );

      final List<GroceryItem> merged = GroceryAggregator.mergeWithExisting(
        generated: <GroceryItem>[],
        existing: <GroceryItem>[manual],
      );

      expect(merged.length, 1);
      expect(merged.single.id, 'man_1');
      expect(merged.single.isChecked, isTrue);
    });

    test('drops unreferenced auto items while preserving matching checked state', () {
      final GroceryItem oldUnused = GroceryItem(
        id: 'old_1',
        weekStartKey: '2026-11-23',
        name: 'Spinach',
        normalizedName: 'spinach',
        quantity: 100,
        unit: 'g',
        normalizedUnit: 'g',
        category: GroceryCategory.produce,
        createdAt: now,
      );
      final GroceryItem oldKept = GroceryItem(
        id: 'old_2',
        weekStartKey: '2026-11-23',
        name: 'Eggs',
        normalizedName: 'eggs',
        quantity: 4,
        unit: 'pcs',
        normalizedUnit: 'pcs',
        category: GroceryCategory.dairy,
        isChecked: true,
        createdAt: now,
      );
      final GroceryItem freshEggs = oldKept.copyWith(
        id: 'new_2',
        quantity: 6,
        isChecked: false,
      );

      final List<GroceryItem> merged = GroceryAggregator.mergeWithExisting(
        generated: <GroceryItem>[freshEggs],
        existing: <GroceryItem>[oldUnused, oldKept],
      );

      expect(merged.length, 1);
      expect(merged.single.id, 'old_2');
      expect(merged.single.quantity, 6);
      expect(merged.single.isChecked, isTrue);
    });
  });
}
