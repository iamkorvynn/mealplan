import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('PlannedMeal edge cases', () {
    test('fromMap falls back gracefully when optional fields are null', () {
      final PlannedMeal meal = PlannedMeal.fromMap(<String, Object?>{
        'id': 'm1',
        'date_key': '2026-11-27',
        'meal_type': null,
        'recipe_id': null,
        'custom_title': null,
        'notes': null,
        'servings': null,
        'created_at': now.toIso8601String(),
      });
      expect(meal.mealType, MealType.dinner);
      expect(meal.isCustom, isTrue);
      expect(meal.notes, '');
      expect(meal.servings, 2);
      expect(meal.displayTitle(const <String, Recipe>{}), 'Quick Meal');
    });

    test('equality distinguishes servings, notes, and dateKey', () {
      final PlannedMeal a = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.lunch,
        customTitle: 'Wrap',
        servings: 2,
        createdAt: now,
      );
      expect(a, isNot(a.copyWith(servings: 3)));
      expect(a, isNot(a.copyWith(notes: 'Spicy')));
      expect(a, isNot(a.copyWith(dateKey: '2026-11-28')));
      expect(a, isNot(a.copyWith(mealType: MealType.dinner)));
    });
  });
}
