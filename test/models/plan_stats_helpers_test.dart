import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';

void main() {
  group('PlanStats helpers', () {
    test('hasPlannedMeals and weekOverWeekDelta handle empty and populated trends', () {
      const PlanStats empty = PlanStats(
        weekStartKey: '2026-11-23',
        mealsPlannedThisWeek: 0,
        slotsFilledThisWeek: 0,
        totalSlotsThisWeek: 28,
        distinctIngredientsThisWeek: 0,
        mostCookedRecipes: <RecipeUsageStat>[],
        weeklyTrend: <WeeklyMealCount>[
          WeeklyMealCount(
            weekStartKey: '2026-11-23',
            weekLabel: 'Nov 23',
            mealCount: 0,
            slotsFilled: 0,
          ),
        ],
      );
      expect(empty.hasPlannedMeals, isFalse);
      expect(empty.weekOverWeekDelta, 0);

      const PlanStats growing = PlanStats(
        weekStartKey: '2026-11-23',
        mealsPlannedThisWeek: 8,
        slotsFilledThisWeek: 8,
        totalSlotsThisWeek: 28,
        distinctIngredientsThisWeek: 10,
        mostCookedRecipes: <RecipeUsageStat>[],
        weeklyTrend: <WeeklyMealCount>[
          WeeklyMealCount(
            weekStartKey: '2026-11-16',
            weekLabel: 'Nov 16',
            mealCount: 5,
            slotsFilled: 5,
          ),
          WeeklyMealCount(
            weekStartKey: '2026-11-23',
            weekLabel: 'Nov 23',
            mealCount: 8,
            slotsFilled: 8,
          ),
        ],
      );
      expect(growing.hasPlannedMeals, isTrue);
      expect(growing.weekOverWeekDelta, 3);
    });
  });
}
