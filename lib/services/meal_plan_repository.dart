import '../models/models.dart';

/// Persistence contract for recipes, planned meals, grocery lists, and settings.
abstract class MealPlanRepository {
  Future<void> initialize();

  // Recipes
  Future<List<Recipe>> getAllRecipes();
  Future<void> saveRecipe(Recipe recipe);
  Future<void> deleteRecipe(String recipeId);

  // Planned meals
  Future<List<PlannedMeal>> getAllPlannedMeals();
  Future<void> savePlannedMeal(PlannedMeal meal);
  Future<void> savePlannedMeals(List<PlannedMeal> meals);
  Future<void> deletePlannedMeal(String mealId);

  // Grocery items
  Future<List<GroceryItem>> getGroceryItemsForWeek(String weekStartKey);
  Future<void> replaceGroceryItemsForWeek(
    String weekStartKey,
    List<GroceryItem> items,
  );
  Future<void> saveGroceryItem(GroceryItem item);
  Future<void> deleteGroceryItem(String itemId);
  Future<void> clearGroceryItemsForWeek(String weekStartKey);

  // Settings & reset
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<void> clearAllData();
}
