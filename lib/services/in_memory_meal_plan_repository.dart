import '../models/models.dart';
import 'meal_plan_repository.dart';

/// In-memory [MealPlanRepository] for fast, deterministic widget and unit tests.
class InMemoryMealPlanRepository implements MealPlanRepository {
  final Map<String, Recipe> _recipes = <String, Recipe>{};
  final Map<String, PlannedMeal> _plannedMeals = <String, PlannedMeal>{};
  final Map<String, GroceryItem> _groceryItems = <String, GroceryItem>{};
  AppSettings _settings = const AppSettings.defaults();

  @override
  Future<void> initialize() async {}

  @override
  Future<List<Recipe>> getAllRecipes() async {
    final List<Recipe> list = _recipes.values.toList();
    list.sort((Recipe a, Recipe b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  @override
  Future<void> saveRecipe(Recipe recipe) async {
    _recipes[recipe.id] = recipe;
  }

  @override
  Future<void> deleteRecipe(String recipeId) async {
    final Recipe? removed = _recipes.remove(recipeId);
    if (removed != null) {
      for (final MapEntry<String, PlannedMeal> entry
          in _plannedMeals.entries.toList()) {
        if (entry.value.recipeId == recipeId) {
          _plannedMeals[entry.key] = entry.value.copyWith(
            clearRecipeId: true,
            customTitle: removed.name,
          );
        }
      }
    }
  }

  @override
  Future<List<PlannedMeal>> getAllPlannedMeals() async {
    final List<PlannedMeal> list = _plannedMeals.values.toList();
    list.sort((PlannedMeal a, PlannedMeal b) {
      final int dateCmp = a.dateKey.compareTo(b.dateKey);
      if (dateCmp != 0) return dateCmp;
      return a.createdAt.compareTo(b.createdAt);
    });
    return list;
  }

  @override
  Future<void> savePlannedMeal(PlannedMeal meal) async {
    _plannedMeals[meal.id] = meal;
  }

  @override
  Future<void> savePlannedMeals(List<PlannedMeal> meals) async {
    for (final PlannedMeal meal in meals) {
      _plannedMeals[meal.id] = meal;
    }
  }

  @override
  Future<void> deletePlannedMeal(String mealId) async {
    _plannedMeals.remove(mealId);
  }

  @override
  Future<List<GroceryItem>> getGroceryItemsForWeek(String weekStartKey) async {
    return _groceryItems.values
        .where((GroceryItem item) => item.weekStartKey == weekStartKey)
        .toList();
  }

  @override
  Future<void> replaceGroceryItemsForWeek(
    String weekStartKey,
    List<GroceryItem> items,
  ) async {
    _groceryItems.removeWhere(
      (_, GroceryItem item) => item.weekStartKey == weekStartKey,
    );
    for (final GroceryItem item in items) {
      _groceryItems[item.id] = item;
    }
  }

  @override
  Future<void> saveGroceryItem(GroceryItem item) async {
    _groceryItems[item.id] = item;
  }

  @override
  Future<void> deleteGroceryItem(String itemId) async {
    _groceryItems.remove(itemId);
  }

  @override
  Future<void> clearGroceryItemsForWeek(String weekStartKey) async {
    _groceryItems.removeWhere(
      (_, GroceryItem item) => item.weekStartKey == weekStartKey,
    );
  }

  @override
  Future<AppSettings> getSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> clearAllData() async {
    _recipes.clear();
    _plannedMeals.clear();
    _groceryItems.clear();
    _settings = const AppSettings.defaults();
  }
}
