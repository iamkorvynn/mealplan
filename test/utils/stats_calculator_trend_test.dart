import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/utils/stats_calculator.dart';

void main() {
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  Recipe makeRec(String id, String name, List<String> ings) => Recipe(
        id: id,
        name: name,
        mealType: MealType.dinner,
        ingredients: ings
            .map((String n) => Ingredient(name: n, quantity: 1, unit: 'pcs'))
            .toList(),
        createdAt: now,
        updatedAt: now,
      );

  group('StatsCalculator trend and tie-breaking', () {
    test('supports 1-week trend window', () {
      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: DateTime(2026, 11, 23),
        allPlannedMeals: <PlannedMeal>[],
        recipesById: <String, Recipe>{},
        trendWeeks: 1,
      );
      expect(stats.weeklyTrend.length, 1);
      expect(stats.weeklyTrend.single.weekStartKey, '2026-11-23');
    });

    test('supports 8-week trend across month boundaries', () {
      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: DateTime(2026, 11, 23),
        allPlannedMeals: <PlannedMeal>[],
        recipesById: <String, Recipe>{},
        trendWeeks: 8,
      );
      expect(stats.weeklyTrend.length, 8);
      expect(stats.weeklyTrend.first.weekStartKey, '2026-10-05');
      expect(stats.weeklyTrend.last.weekStartKey, '2026-11-23');
    });

    test('counts slotsFilled distinctly when multiple meals share one slot', () {
      final List<PlannedMeal> meals = <PlannedMeal>[
        PlannedMeal(
          id: 'm1',
          dateKey: '2026-11-23',
          mealType: MealType.dinner,
          customTitle: 'Main',
          createdAt: now,
        ),
        PlannedMeal(
          id: 'm2',
          dateKey: '2026-11-23',
          mealType: MealType.dinner,
          customTitle: 'Side',
          createdAt: now,
        ),
      ];
      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: DateTime(2026, 11, 23),
        allPlannedMeals: meals,
        recipesById: <String, Recipe>{},
      );
      expect(stats.mealsPlannedThisWeek, 2);
      expect(stats.slotsFilledThisWeek, 1);
    });

    test('deduplicates distinct ingredients case-insensitively across week', () {
      final Recipe r1 = makeRec('r1', 'Soup', <String>['Onion', 'Carrot']);
      final Recipe r2 = makeRec('r2', 'Stew', <String>['  ONION ', 'Potato']);
      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: DateTime(2026, 11, 23),
        allPlannedMeals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-23',
            mealType: MealType.lunch,
            recipeId: 'r1',
            createdAt: now,
          ),
          PlannedMeal(
            id: 'm2',
            dateKey: '2026-11-24',
            mealType: MealType.dinner,
            recipeId: 'r2',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': r1, 'r2': r2},
      );
      expect(stats.distinctIngredientsThisWeek, 3);
    });

    test('breaks ties in mostCookedRecipes alphabetically by recipeName', () {
      final Recipe zb = makeRec('r1', 'Zucchini Bake', <String>[]);
      final Recipe ap = makeRec('r2', 'Apple Crisp', <String>[]);
      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: DateTime(2026, 11, 23),
        allPlannedMeals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-23',
            mealType: MealType.dinner,
            recipeId: 'r1',
            createdAt: now,
          ),
          PlannedMeal(
            id: 'm2',
            dateKey: '2026-11-24',
            mealType: MealType.snack,
            recipeId: 'r2',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{'r1': zb, 'r2': ap},
      );
      expect(stats.mostCookedRecipes[0].recipeName, 'Apple Crisp');
      expect(stats.mostCookedRecipes[1].recipeName, 'Zucchini Bake');
    });

    test('excludes meals from outside current week from mealsPlannedThisWeek', () {
      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: DateTime(2026, 11, 23),
        allPlannedMeals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-22',
            mealType: MealType.dinner,
            customTitle: 'Prev Week',
            createdAt: now,
          ),
          PlannedMeal(
            id: 'm2',
            dateKey: '2026-11-30',
            mealType: MealType.dinner,
            customTitle: 'Next Week',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{},
      );
      expect(stats.mealsPlannedThisWeek, 0);
      expect(stats.slotsFilledThisWeek, 0);
    });

    test('tracks trend across year rollover from Dec 2026 to Jan 2027', () {
      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: DateTime(2027, 1, 4),
        allPlannedMeals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-12-30',
            mealType: MealType.dinner,
            customTitle: 'NYE Prep',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{},
        trendWeeks: 2,
      );
      expect(stats.weeklyTrend[0].weekStartKey, '2026-12-28');
      expect(stats.weeklyTrend[0].mealCount, 1);
      expect(stats.weeklyTrend[1].weekStartKey, '2027-01-04');
      expect(stats.weeklyTrend[1].mealCount, 0);
    });

    test('handles deleted/missing recipeIds gracefully in stats calculation', () {
      final PlanStats stats = StatsCalculator.compute(
        selectedWeekStart: DateTime(2026, 11, 23),
        allPlannedMeals: <PlannedMeal>[
          PlannedMeal(
            id: 'm1',
            dateKey: '2026-11-24',
            mealType: MealType.lunch,
            recipeId: 'deleted_id',
            createdAt: now,
          ),
        ],
        recipesById: <String, Recipe>{},
      );
      expect(stats.mealsPlannedThisWeek, 1);
      expect(stats.mostCookedRecipes, isEmpty);
      expect(stats.distinctIngredientsThisWeek, 0);
    });
  });
}
