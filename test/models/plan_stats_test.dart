import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/meal_type.dart';
import 'package:mealplan/models/plan_stats.dart';

void main() {
  group('PlanStats', () {
    test('completionRatio computes fraction and handles zero total', () {
      const PlanStats normal = PlanStats(
        weekStartKey: '2026-11-23',
        mealsPlannedThisWeek: 14,
        slotsFilledThisWeek: 14,
        totalSlotsThisWeek: 28,
        distinctIngredientsThisWeek: 18,
        mostCookedRecipes: <RecipeUsageStat>[],
        weeklyTrend: <WeeklyMealCount>[],
      );
      expect(normal.completionRatio, 0.5);

      const PlanStats emptyTotal = PlanStats(
        weekStartKey: '2026-11-23',
        mealsPlannedThisWeek: 5,
        slotsFilledThisWeek: 5,
        totalSlotsThisWeek: 0,
        distinctIngredientsThisWeek: 0,
        mostCookedRecipes: <RecipeUsageStat>[],
        weeklyTrend: <WeeklyMealCount>[],
      );
      expect(emptyTotal.completionRatio, 0.0);

      const PlanStats overflow = PlanStats(
        weekStartKey: '2026-11-23',
        mealsPlannedThisWeek: 35,
        slotsFilledThisWeek: 35,
        totalSlotsThisWeek: 28,
        distinctIngredientsThisWeek: 20,
        mostCookedRecipes: <RecipeUsageStat>[],
        weeklyTrend: <WeeklyMealCount>[],
      );
      expect(overflow.completionRatio, 1.0);
    });

    test('RecipeUsageStat and WeeklyMealCount implement value equality', () {
      const RecipeUsageStat a = RecipeUsageStat(
        recipeId: 'r1',
        recipeName: 'Tacos',
        mealType: MealType.dinner,
        count: 3,
      );
      const RecipeUsageStat b = RecipeUsageStat(
        recipeId: 'r1',
        recipeName: 'Tacos',
        mealType: MealType.dinner,
        count: 3,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);

      const WeeklyMealCount w1 = WeeklyMealCount(
        weekStartKey: '2026-11-23',
        weekLabel: 'Nov 23',
        mealCount: 10,
        slotsFilled: 9,
      );
      const WeeklyMealCount w2 = WeeklyMealCount(
        weekStartKey: '2026-11-23',
        weekLabel: 'Nov 23',
        mealCount: 10,
        slotsFilled: 9,
      );
      expect(w1, w2);
      expect(w1.hashCode, w2.hashCode);
    });
  });
}
