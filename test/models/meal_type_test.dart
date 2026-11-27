import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mealplan/models/meal_type.dart';

void main() {
  group('MealType', () {
    test('has four slots in chronological sortOrder', () {
      expect(MealType.values.length, 4);
      expect(MealType.breakfast.sortOrder, 0);
      expect(MealType.lunch.sortOrder, 1);
      expect(MealType.dinner.sortOrder, 2);
      expect(MealType.snack.sortOrder, 3);
    });

    test('exposes non-empty labels, shortLabels, keys, and icons', () {
      for (final MealType type in MealType.values) {
        expect(type.key, isNotEmpty);
        expect(type.label, isNotEmpty);
        expect(type.shortLabel, isNotEmpty);
        expect(type.icon, isA<IconData>());
      }
    });

    test('fromKey parses exact keys', () {
      expect(MealType.fromKey('breakfast'), MealType.breakfast);
      expect(MealType.fromKey('lunch'), MealType.lunch);
      expect(MealType.fromKey('dinner'), MealType.dinner);
      expect(MealType.fromKey('snack'), MealType.snack);
    });

    test('fromKey trims whitespace and ignores case', () {
      expect(MealType.fromKey('  BREAKFAST  '), MealType.breakfast);
      expect(MealType.fromKey('Lunch'), MealType.lunch);
      expect(MealType.fromKey('\tSnack\n'), MealType.snack);
    });

    test('fromKey falls back to dinner for unknown keys', () {
      expect(MealType.fromKey('brunch'), MealType.dinner);
      expect(MealType.fromKey(''), MealType.dinner);
    });
  });
}
