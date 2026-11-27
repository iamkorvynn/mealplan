import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';

void main() {
  group('Enum key serialization roundtrips', () {
    for (final MealType type in MealType.values) {
      test('MealType.${type.name} roundtrips via key', () {
        expect(MealType.fromKey(type.key), type);
      });
    }

    for (final GroceryCategory category in GroceryCategory.values) {
      test('GroceryCategory.${category.name} roundtrips via key', () {
        expect(GroceryCategory.fromKey(category.key), category);
      });
    }

    for (final AppThemeMode mode in AppThemeMode.values) {
      test('AppThemeMode.${mode.name} roundtrips via key', () {
        expect(AppThemeMode.fromKey(mode.key), mode);
      });
    }
  });
}
