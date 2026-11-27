import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('PlannedMeal helpers', () {
    test('slotKey combines dateKey and mealType key', () {
      final PlannedMeal meal = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        customTitle: 'Soup',
        createdAt: now,
      );
      expect(meal.slotKey, '2026-11-27::dinner');
    });

    test('isForDate matches exact dateKey only', () {
      final PlannedMeal meal = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.lunch,
        customTitle: 'Wrap',
        createdAt: now,
      );
      expect(meal.isForDate('2026-11-27'), isTrue);
      expect(meal.isForDate('2026-11-28'), isFalse);
    });
  });
}
