import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/database_helper.dart';
import 'package:mealplan/services/sqlite_meal_plan_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late Directory tempDir;
  late DatabaseHelper helper;
  late SqliteMealPlanRepository repo;
  final DateTime now = DateTime(2026, 11, 27, 9, 0);

  setUp(() async {
    tempDir = Directory.systemTemp.createTempSync('mealplan_sqlite_rec_');
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: p.join(tempDir.path, 'mealplan.db'),
    );
    repo = SqliteMealPlanRepository(helper);
    await repo.initialize();
  });

  tearDown(() async {
    await helper.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('SqliteMealPlanRepository Recipes', () {
    test('starts completely empty with zero recipes', () async {
      expect(await repo.getAllRecipes(), isEmpty);
    });

    test('saves and loads recipes with ordered ingredients', () async {
      final Recipe recipe = Recipe(
        id: 'rec_1',
        name: 'Herb Pasta',
        mealType: MealType.dinner,
        prepTimeMinutes: 20,
        servings: 4,
        ingredients: const <Ingredient>[
          Ingredient(
            id: 'i1',
            name: 'Pasta',
            quantity: 300,
            unit: 'g',
            category: GroceryCategory.pantry,
          ),
          Ingredient(
            id: 'i2',
            name: 'Basil',
            quantity: 1,
            unit: 'bunch',
            category: GroceryCategory.produce,
          ),
        ],
        notes: 'Toss with olive oil',
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      );

      await repo.saveRecipe(recipe);
      final List<Recipe> loaded = await repo.getAllRecipes();
      expect(loaded.length, 1);
      expect(loaded.first, recipe);
      expect(loaded.first.ingredients[0].name, 'Pasta');
      expect(loaded.first.ingredients[1].name, 'Basil');
    });

    test('updates recipe and replaces ingredients cleanly', () async {
      final Recipe original = Recipe(
        id: 'rec_1',
        name: 'Toast',
        mealType: MealType.breakfast,
        ingredients: const <Ingredient>[
          Ingredient(id: 'i1', name: 'Bread', quantity: 2, unit: 'slice'),
          Ingredient(id: 'i2', name: 'Butter', quantity: 1, unit: 'tbsp'),
        ],
        createdAt: now,
        updatedAt: now,
      );
      await repo.saveRecipe(original);

      final Recipe updated = original.copyWith(
        name: 'Avocado Toast',
        ingredients: const <Ingredient>[
          Ingredient(id: 'i1', name: 'Bread', quantity: 2, unit: 'slice'),
          Ingredient(id: 'i3', name: 'Avocado', quantity: 1, unit: 'pcs'),
        ],
      );
      await repo.saveRecipe(updated);

      final List<Recipe> loaded = await repo.getAllRecipes();
      expect(loaded.single.name, 'Avocado Toast');
      expect(loaded.single.ingredients.length, 2);
      expect(loaded.single.ingredients[1].name, 'Avocado');
    });

    test('orders favorites first then alphabetically by name', () async {
      await repo.saveRecipe(Recipe(
        id: 'r1',
        name: 'Ziti',
        mealType: MealType.dinner,
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ));
      await repo.saveRecipe(Recipe(
        id: 'r2',
        name: 'Apple Pie',
        mealType: MealType.snack,
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      ));
      await repo.saveRecipe(Recipe(
        id: 'r3',
        name: 'Miso Soup',
        mealType: MealType.lunch,
        isFavorite: true,
        createdAt: now,
        updatedAt: now,
      ));

      final List<Recipe> loaded = await repo.getAllRecipes();
      expect(loaded.map((Recipe r) => r.name).toList(), <String>[
        'Miso Soup',
        'Apple Pie',
        'Ziti',
      ]);
    });

    test('deleteRecipe preserves planned meal name as customTitle', () async {
      await repo.saveRecipe(Recipe(
        id: 'r1',
        name: 'Chili',
        mealType: MealType.dinner,
        createdAt: now,
        updatedAt: now,
      ));
      await repo.savePlannedMeal(PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        recipeId: 'r1',
        createdAt: now,
      ));

      await repo.deleteRecipe('r1');
      expect(await repo.getAllRecipes(), isEmpty);

      final List<PlannedMeal> meals = await repo.getAllPlannedMeals();
      expect(meals.single.recipeId, isNull);
      expect(meals.single.customTitle, 'Chili');
    });
  });
}
