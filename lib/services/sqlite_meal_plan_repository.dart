import 'package:sqflite/sqflite.dart';

import '../models/models.dart';
import '../utils/id_generator.dart';
import 'database_helper.dart';
import 'meal_plan_repository.dart';

/// SQLite-backed implementation of [MealPlanRepository].
class SqliteMealPlanRepository implements MealPlanRepository {
  SqliteMealPlanRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  @override
  Future<void> initialize() async {
    await _dbHelper.database;
  }

  @override
  Future<List<Recipe>> getAllRecipes() async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> recipeRows = await db.query(
      'recipes',
      orderBy: 'is_favorite DESC, name COLLATE NOCASE ASC',
    );
    if (recipeRows.isEmpty) return <Recipe>[];

    final List<Map<String, Object?>> ingredientRows = await db.query(
      'recipe_ingredients',
      orderBy: 'sort_order ASC',
    );
    final Map<String, List<Ingredient>> ingredientsByRecipe =
        <String, List<Ingredient>>{};
    for (final Map<String, Object?> row in ingredientRows) {
      final String recipeId = row['recipe_id'] as String;
      ingredientsByRecipe
          .putIfAbsent(recipeId, () => <Ingredient>[])
          .add(Ingredient.fromMap(row));
    }

    return recipeRows.map((Map<String, Object?> row) {
      final String id = row['id'] as String;
      return Recipe.fromMap(
        row,
        ingredients: ingredientsByRecipe[id] ?? <Ingredient>[],
      );
    }).toList();
  }

  @override
  Future<void> saveRecipe(Recipe recipe) async {
    final Database db = await _dbHelper.database;
    await db.transaction((Transaction txn) async {
      await txn.insert(
        'recipes',
        recipe.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete(
        'recipe_ingredients',
        where: 'recipe_id = ?',
        whereArgs: <Object?>[recipe.id],
      );
      for (int i = 0; i < recipe.ingredients.length; i++) {
        final Ingredient ing = recipe.ingredients[i];
        final String ingId = ing.id ?? IdGenerator.next('ing');
        await txn.insert(
          'recipe_ingredients',
          ing.copyWith(id: ingId).toMap(recipeId: recipe.id, sortOrder: i),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<void> deleteRecipe(String recipeId) async {
    final Database db = await _dbHelper.database;
    await db.transaction((Transaction txn) async {
      final List<Map<String, Object?>> rows = await txn.query(
        'recipes',
        columns: <String>['name'],
        where: 'id = ?',
        whereArgs: <Object?>[recipeId],
      );
      if (rows.isNotEmpty) {
        final String recipeName = (rows.first['name'] as String?) ?? '';
        await txn.update(
          'planned_meals',
          <String, Object?>{
            'recipe_id': null,
            'custom_title': recipeName,
          },
          where: 'recipe_id = ?',
          whereArgs: <Object?>[recipeId],
        );
      }
      await txn.delete(
        'recipes',
        where: 'id = ?',
        whereArgs: <Object?>[recipeId],
      );
    });
  }

  @override
  Future<List<PlannedMeal>> getAllPlannedMeals() async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'planned_meals',
      orderBy: 'date_key ASC, created_at ASC',
    );
    return rows.map(PlannedMeal.fromMap).toList();
  }

  @override
  Future<void> savePlannedMeal(PlannedMeal meal) async {
    final Database db = await _dbHelper.database;
    await db.insert(
      'planned_meals',
      meal.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> savePlannedMeals(List<PlannedMeal> meals) async {
    if (meals.isEmpty) return;
    final Database db = await _dbHelper.database;
    await db.transaction((Transaction txn) async {
      for (final PlannedMeal meal in meals) {
        await txn.insert(
          'planned_meals',
          meal.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<void> deletePlannedMeal(String mealId) async {
    final Database db = await _dbHelper.database;
    await db.delete(
      'planned_meals',
      where: 'id = ?',
      whereArgs: <Object?>[mealId],
    );
  }

  @override
  Future<List<GroceryItem>> getGroceryItemsForWeek(String weekStartKey) async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'grocery_items',
      where: 'week_start_key = ?',
      whereArgs: <Object?>[weekStartKey],
    );
    return rows.map(GroceryItem.fromMap).toList();
  }

  @override
  Future<void> replaceGroceryItemsForWeek(
    String weekStartKey,
    List<GroceryItem> items,
  ) async {
    final Database db = await _dbHelper.database;
    await db.transaction((Transaction txn) async {
      await txn.delete(
        'grocery_items',
        where: 'week_start_key = ?',
        whereArgs: <Object?>[weekStartKey],
      );
      for (final GroceryItem item in items) {
        await txn.insert(
          'grocery_items',
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<void> saveGroceryItem(GroceryItem item) async {
    final Database db = await _dbHelper.database;
    await db.insert(
      'grocery_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteGroceryItem(String itemId) async {
    final Database db = await _dbHelper.database;
    await db.delete(
      'grocery_items',
      where: 'id = ?',
      whereArgs: <Object?>[itemId],
    );
  }

  @override
  Future<void> clearGroceryItemsForWeek(String weekStartKey) async {
    final Database db = await _dbHelper.database;
    await db.delete(
      'grocery_items',
      where: 'week_start_key = ?',
      whereArgs: <Object?>[weekStartKey],
    );
  }

  @override
  Future<AppSettings> getSettings() async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query('settings');
    if (rows.isEmpty) {
      return const AppSettings.defaults();
    }
    final Map<String, String> map = <String, String>{};
    for (final Map<String, Object?> row in rows) {
      map[row['key'] as String] = row['value'] as String;
    }
    return AppSettings.fromStringMap(map);
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final Database db = await _dbHelper.database;
    final Map<String, String> entries = settings.toStringMap();
    await db.transaction((Transaction txn) async {
      for (final MapEntry<String, String> entry in entries.entries) {
        await txn.insert(
          'settings',
          <String, Object?>{'key': entry.key, 'value': entry.value},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<void> clearAllData() async {
    final Database db = await _dbHelper.database;
    await db.transaction((Transaction txn) async {
      await txn.delete('grocery_items');
      await txn.delete('planned_meals');
      await txn.delete('recipe_ingredients');
      await txn.delete('recipes');
      await txn.delete('settings');
    });
  }
}
