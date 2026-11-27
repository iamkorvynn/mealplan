import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/utils/stats_calculator.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  group('StatsCalculator breakdown helpers', () {
    test('mealTypeBreakdown counts every MealType accurately', () {
      final List<PlannedMeal> meals = <PlannedMeal>[
        PlannedMeal(
          id: 'm1',
          dateKey: '2026-11-23',
          mealType: MealType.breakfast,
          customTitle: 'Oats',
          createdAt: now,
        ),
        PlannedMeal(
          id: 'm2',
          dateKey: '2026-11-23',
          mealType: MealType.dinner,
          customTitle: 'Soup',
          createdAt: now,
        ),
        PlannedMeal(
          id: 'm3',
          dateKey: '2026-11-24',
          mealType: MealType.dinner,
          customTitle: 'Pasta',
          createdAt: now,
        ),
      ];

      final Map<MealType, int> breakdown =
          StatsCalculator.mealTypeBreakdown(meals);
      expect(breakdown[MealType.breakfast], 1);
      expect(breakdown[MealType.lunch], 0);
      expect(breakdown[MealType.dinner], 2);
      expect(breakdown[MealType.snack], 0);
    });

    test('busiestDateKey finds the most planned date and breaks ties earliest', () {
      expect(StatsCalculator.busiestDateKey(<PlannedMeal>[]), isNull);

      final List<PlannedMeal> meals = <PlannedMeal>[
        PlannedMeal(
          id: 'm1',
          dateKey: '2026-11-25',
          mealType: MealType.lunch,
          customTitle: 'A',
          createdAt: now,
        ),
        PlannedMeal(
          id: 'm2',
          dateKey: '2026-11-24',
          mealType: MealType.breakfast,
          customTitle: 'B',
          createdAt: now,
        ),
        PlannedMeal(
          id: 'm3',
          dateKey: '2026-11-24',
          mealType: MealType.dinner,
          customTitle: 'C',
          createdAt: now,
        ),
      ];

      expect(StatsCalculator.busiestDateKey(meals), '2026-11-24');
    });
  });
}
