import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/grocery_contribution.dart';
import 'package:mealplan/models/meal_type.dart';

void main() {
  group('GroceryContribution', () {
    test('toJson and fromJson roundtrip preserves all fields', () {
      const GroceryContribution original = GroceryContribution(
        plannedMealId: 'meal_1',
        mealTitle: 'Veggie Tacos',
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        quantity: 2.5,
        unit: 'pcs',
      );
      final Map<String, Object?> json = original.toJson();
      final GroceryContribution restored = GroceryContribution.fromJson(json);
      expect(restored, original);
      expect(restored.hashCode, original.hashCode);
    });

    test('fromJson provides safe defaults when keys are missing', () {
      final GroceryContribution restored = GroceryContribution.fromJson(
        <String, Object?>{},
      );
      expect(restored.plannedMealId, '');
      expect(restored.mealTitle, '');
      expect(restored.dateKey, '');
      expect(restored.mealType, MealType.dinner);
      expect(restored.quantity, 0.0);
      expect(restored.unit, '');
    });
  });
}
