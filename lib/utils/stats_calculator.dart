import '../core/constants.dart';
import '../models/ingredient.dart';
import '../models/plan_stats.dart';
import '../models/planned_meal.dart';
import '../models/recipe.dart';
import 'date_utils.dart';
import 'ingredient_normalizer.dart';

/// Computes weekly planning statistics, top recipes, and week-over-week trends.
class StatsCalculator {
  StatsCalculator._();

  /// Computes a [PlanStats] snapshot for [selectedWeekStart].
  static PlanStats compute({
    required DateTime selectedWeekStart,
    required List<PlannedMeal> allPlannedMeals,
    required Map<String, Recipe> recipesById,
    int trendWeeks = 6,
  }) {
    final DateTime cleanWeekStart = AppDateUtils.stripTime(selectedWeekStart);
    final String weekStartKey = AppDateUtils.dateKey(cleanWeekStart);
    final Set<String> currentWeekKeys = AppDateUtils.weekDateKeys(
      cleanWeekStart,
    ).toSet();

    final List<PlannedMeal> weekMeals = allPlannedMeals
        .where((PlannedMeal m) => currentWeekKeys.contains(m.dateKey))
        .toList();

    final Set<String> filledSlots = <String>{};
    final Set<String> distinctIngredients = <String>{};

    for (final PlannedMeal meal in weekMeals) {
      filledSlots.add('${meal.dateKey}::${meal.mealType.key}');
      if (meal.recipeId != null) {
        final Recipe? recipe = recipesById[meal.recipeId];
        if (recipe != null) {
          for (final Ingredient ing in recipe.ingredients) {
            final String norm = IngredientNormalizer.normalizeName(ing.name);
            if (norm.isNotEmpty) {
              distinctIngredients.add(norm);
            }
          }
        }
      }
    }

    // Most-cooked recipes across all planned meals.
    final Map<String, int> recipeCounts = <String, int>{};
    for (final PlannedMeal meal in allPlannedMeals) {
      final String? recipeId = meal.recipeId;
      if (recipeId != null && recipesById.containsKey(recipeId)) {
        recipeCounts[recipeId] = (recipeCounts[recipeId] ?? 0) + 1;
      }
    }

    final List<RecipeUsageStat> mostCooked = recipeCounts.entries.map((
      MapEntry<String, int> entry,
    ) {
      final Recipe recipe = recipesById[entry.key]!;
      return RecipeUsageStat(
        recipeId: recipe.id,
        recipeName: recipe.name,
        mealType: recipe.mealType,
        count: entry.value,
      );
    }).toList();

    mostCooked.sort((RecipeUsageStat a, RecipeUsageStat b) {
      final int countCmp = b.count.compareTo(a.count);
      if (countCmp != 0) return countCmp;
      return a.recipeName.toLowerCase().compareTo(b.recipeName.toLowerCase());
    });

    // Week-over-week trend ending on selectedWeekStart.
    final List<WeeklyMealCount> trend = <WeeklyMealCount>[];
    for (int offset = trendWeeks - 1; offset >= 0; offset--) {
      final DateTime wStart = DateTime(
        cleanWeekStart.year,
        cleanWeekStart.month,
        cleanWeekStart.day - (offset * 7),
      );
      final Set<String> wKeys = AppDateUtils.weekDateKeys(wStart).toSet();
      final List<PlannedMeal> wMeals = allPlannedMeals
          .where((PlannedMeal m) => wKeys.contains(m.dateKey))
          .toList();
      final Set<String> wSlots = wMeals
          .map((PlannedMeal m) => '${m.dateKey}::${m.mealType.key}')
          .toSet();
      trend.add(
        WeeklyMealCount(
          weekStartKey: AppDateUtils.dateKey(wStart),
          weekLabel: AppDateUtils.formatShortMonthDay(wStart),
          mealCount: wMeals.length,
          slotsFilled: wSlots.length,
        ),
      );
    }

    return PlanStats(
      weekStartKey: weekStartKey,
      mealsPlannedThisWeek: weekMeals.length,
      slotsFilledThisWeek: filledSlots.length,
      totalSlotsThisWeek: AppConstants.totalSlotsPerWeek,
      distinctIngredientsThisWeek: distinctIngredients.length,
      mostCookedRecipes: mostCooked,
      weeklyTrend: trend,
    );
  }
}
