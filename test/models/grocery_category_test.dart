import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/grocery_category.dart';

void main() {
  group('GroceryCategory', () {
    test('defines five aisle categories in expected sort order', () {
      expect(GroceryCategory.values.length, 5);
      expect(GroceryCategory.produce.sortOrder, 0);
      expect(GroceryCategory.dairy.sortOrder, 1);
      expect(GroceryCategory.meat.sortOrder, 2);
      expect(GroceryCategory.pantry.sortOrder, 3);
      expect(GroceryCategory.other.sortOrder, 4);
    });

    test('exposes distinct labels and icons', () {
      final Set<String> labels =
          GroceryCategory.values.map((GroceryCategory c) => c.label).toSet();
      expect(labels.length, 5);
      for (final GroceryCategory category in GroceryCategory.values) {
        expect(category.key, isNotEmpty);
        expect(category.icon, isA<IconData>());
      }
    });

    test('fromKey parses exact and normalized keys', () {
      expect(GroceryCategory.fromKey('produce'), GroceryCategory.produce);
      expect(GroceryCategory.fromKey('DAIRY'), GroceryCategory.dairy);
      expect(GroceryCategory.fromKey(' meat '), GroceryCategory.meat);
      expect(GroceryCategory.fromKey('Pantry'), GroceryCategory.pantry);
      expect(GroceryCategory.fromKey('other'), GroceryCategory.other);
    });

    test('fromKey falls back to other on unknown values', () {
      expect(GroceryCategory.fromKey('bakery'), GroceryCategory.other);
      expect(GroceryCategory.fromKey(''), GroceryCategory.other);
    });
  });
}
