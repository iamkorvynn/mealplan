import 'meal_type.dart';

/// Frequency summary for a recipe across planned meals.
class RecipeUsageStat {
  const RecipeUsageStat({
    required this.recipeId,
    required this.recipeName,
    required this.mealType,
    required this.count,
  });

  final String recipeId;
  final String recipeName;
  final MealType mealType;
  final int count;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RecipeUsageStat &&
        other.recipeId == recipeId &&
        other.recipeName == recipeName &&
        other.mealType == mealType &&
        other.count == count;
  }

  @override
  int get hashCode => Object.hash(recipeId, recipeName, mealType, count);
}

/// Planned meal count for a single week used in week-over-week trends.
class WeeklyMealCount {
  const WeeklyMealCount({
    required this.weekStartKey,
    required this.weekLabel,
    required this.mealCount,
    required this.slotsFilled,
  });

  final String weekStartKey;
  final String weekLabel;
  final int mealCount;
  final int slotsFilled;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WeeklyMealCount &&
        other.weekStartKey == weekStartKey &&
        other.weekLabel == weekLabel &&
        other.mealCount == mealCount &&
        other.slotsFilled == slotsFilled;
  }

  @override
  int get hashCode =>
      Object.hash(weekStartKey, weekLabel, mealCount, slotsFilled);
}

/// Aggregated planning statistics for a given week and historical window.
class PlanStats {
  const PlanStats({
    required this.weekStartKey,
    required this.mealsPlannedThisWeek,
    required this.slotsFilledThisWeek,
    required this.totalSlotsThisWeek,
    required this.distinctIngredientsThisWeek,
    required this.mostCookedRecipes,
    required this.weeklyTrend,
  });

  final String weekStartKey;
  final int mealsPlannedThisWeek;
  final int slotsFilledThisWeek;
  final int totalSlotsThisWeek;
  final int distinctIngredientsThisWeek;
  final List<RecipeUsageStat> mostCookedRecipes;
  final List<WeeklyMealCount> weeklyTrend;

  /// Ratio of filled meal slots in [0.0, 1.0].
  double get completionRatio {
    if (totalSlotsThisWeek <= 0) return 0.0;
    return (slotsFilledThisWeek / totalSlotsThisWeek).clamp(0.0, 1.0);
  }
}
