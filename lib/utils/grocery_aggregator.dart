import '../models/grocery_category.dart';
import '../models/grocery_contribution.dart';
import '../models/grocery_item.dart';
import '../models/ingredient.dart';
import '../models/planned_meal.dart';
import '../models/recipe.dart';
import 'category_guesser.dart';
import 'id_generator.dart';
import 'ingredient_normalizer.dart';

class _AggregationBucket {
  _AggregationBucket({
    required this.displayName,
    required this.normalizedName,
    required this.unit,
    required this.normalizedUnit,
    required this.category,
  });

  final String displayName;
  final String normalizedName;
  final String unit;
  final String normalizedUnit;
  GroceryCategory category;
  double quantity = 0;
  final List<GroceryContribution> contributions = <GroceryContribution>[];
}

/// Aggregates planned meal ingredients into a categorized, deduplicated grocery list.
class GroceryAggregator {
  GroceryAggregator._();

  /// Generates aggregated grocery items for a week's [meals] using [recipesById].
  ///
  /// Ingredient names are normalized (trimmed + lowercased) before grouping,
  /// and quantities are summed only when normalized units also match.
  static List<GroceryItem> aggregateFromMeals({
    required String weekStartKey,
    required List<PlannedMeal> meals,
    required Map<String, Recipe> recipesById,
    DateTime? now,
  }) {
    final DateTime timestamp = now ?? DateTime.now();
    final Map<String, _AggregationBucket> buckets =
        <String, _AggregationBucket>{};

    for (final PlannedMeal meal in meals) {
      final String? recipeId = meal.recipeId;
      if (recipeId == null) continue;
      final Recipe? recipe = recipesById[recipeId];
      if (recipe == null) continue;

      final List<Ingredient> scaled = recipe.scaledIngredients(meal.servings);
      for (final Ingredient ingredient in scaled) {
        final String normName = IngredientNormalizer.normalizeName(
          ingredient.name,
        );
        if (normName.isEmpty) continue;

        final String normUnit = IngredientNormalizer.normalizeUnit(
          ingredient.unit,
        );
        final String key = '$normName::$normUnit';

        final GroceryCategory resolvedCategory =
            ingredient.category == GroceryCategory.other
                ? CategoryGuesser.guess(ingredient.name)
                : ingredient.category;

        final _AggregationBucket bucket = buckets.putIfAbsent(
          key,
          () => _AggregationBucket(
            displayName: IngredientNormalizer.formatDisplayName(
              ingredient.name,
            ),
            normalizedName: normName,
            unit: ingredient.unit.trim(),
            normalizedUnit: normUnit,
            category: resolvedCategory,
          ),
        );

        if (bucket.category == GroceryCategory.other &&
            resolvedCategory != GroceryCategory.other) {
          bucket.category = resolvedCategory;
        }

        bucket.quantity += ingredient.quantity;
        bucket.contributions.add(
          GroceryContribution(
            plannedMealId: meal.id,
            mealTitle: recipe.name,
            dateKey: meal.dateKey,
            mealType: meal.mealType,
            quantity: ingredient.quantity,
            unit: ingredient.unit.trim(),
          ),
        );
      }
    }

    final List<GroceryItem> result = buckets.values.map((
      _AggregationBucket b,
    ) {
      return GroceryItem(
        id: IdGenerator.next('groc'),
        weekStartKey: weekStartKey,
        name: b.displayName,
        normalizedName: b.normalizedName,
        quantity: b.quantity,
        unit: b.unit,
        normalizedUnit: b.normalizedUnit,
        category: b.category,
        contributions: List<GroceryContribution>.unmodifiable(b.contributions),
        createdAt: timestamp,
      );
    }).toList();

    sortItems(result);
    return result;
  }

  /// Merges newly [generated] items with [existing] items for the same week.
  ///
  /// Preserves manual items (`isManual == true`), checked states, and optionally
  /// preserves user-edited quantities unless [preserveEdits] is `false`.
  static List<GroceryItem> mergeWithExisting({
    required List<GroceryItem> generated,
    required List<GroceryItem> existing,
    bool preserveEdits = true,
  }) {
    final Map<String, GroceryItem> existingByKey = <String, GroceryItem>{};
    final List<GroceryItem> manualItems = <GroceryItem>[];

    for (final GroceryItem item in existing) {
      if (item.isManual) {
        manualItems.add(item);
      } else {
        existingByKey[item.aggregationKey] = item;
      }
    }

    final List<GroceryItem> merged = <GroceryItem>[];
    for (final GroceryItem fresh in generated) {
      final GroceryItem? prior = existingByKey[fresh.aggregationKey];
      if (prior == null) {
        merged.add(fresh);
      } else {
        merged.add(
          fresh.copyWith(
            id: prior.id,
            isChecked: prior.isChecked,
            isEdited: preserveEdits ? prior.isEdited : false,
            quantity: (preserveEdits && prior.isEdited)
                ? prior.quantity
                : fresh.quantity,
            category: (preserveEdits && prior.isEdited)
                ? prior.category
                : fresh.category,
          ),
        );
      }
    }

    merged.addAll(manualItems);
    sortItems(merged);
    return merged;
  }

  /// Sorts grocery items by category aisle order, then name, then unit.
  static void sortItems(List<GroceryItem> items) {
    items.sort((GroceryItem a, GroceryItem b) {
      final int catCmp = a.category.sortOrder.compareTo(b.category.sortOrder);
      if (catCmp != 0) return catCmp;
      final int nameCmp = a.normalizedName.compareTo(b.normalizedName);
      if (nameCmp != 0) return nameCmp;
      return a.normalizedUnit.compareTo(b.normalizedUnit);
    });
  }
}
