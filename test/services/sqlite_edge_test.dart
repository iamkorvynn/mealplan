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
    tempDir = Directory.systemTemp.createTempSync('mealplan_sqlite_edge_');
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

  group('SqliteMealPlanRepository edge cases', () {
    test('saves and loads recipe with zero ingredients', () async {
      final Recipe emptyIng = Recipe(
        id: 'r_empty',
        name: 'Quick Fruit',
        mealType: MealType.snack,
        ingredients: const <Ingredient>[],
        createdAt: now,
        updatedAt: now,
      );
      await repo.saveRecipe(emptyIng);
      final Recipe loaded = (await repo.getAllRecipes()).single;
      expect(loaded.ingredients, isEmpty);
      expect(loaded.name, 'Quick Fruit');
    });

    test('preserves unicode and quotes in recipe names and notes', () async {
      final Recipe rec = Recipe(
        id: 'r_uni',
        name: "Crème Brûlée & Chef's Salad",
        mealType: MealType.snack,
        notes: 'Use "fresh" vanilla bean 🍮',
        createdAt: now,
        updatedAt: now,
      );
      await repo.saveRecipe(rec);
      final Recipe loaded = (await repo.getAllRecipes()).single;
      expect(loaded.name, rec.name);
      expect(loaded.notes, rec.notes);
    });

    test('deleting nonexistent recipe, meal, or grocery item is a safe no-op', () async {
      await repo.deleteRecipe('does_not_exist');
      await repo.deletePlannedMeal('does_not_exist');
      await repo.deleteGroceryItem('does_not_exist');
      expect(await repo.getAllRecipes(), isEmpty);
    });

    test('savePlannedMeals handles empty batch without throwing', () async {
      await repo.savePlannedMeals(<PlannedMeal>[]);
      expect(await repo.getAllPlannedMeals(), isEmpty);
    });

    test('replaceGroceryItemsForWeek with empty list clears that week only', () async {
      await repo.saveGroceryItem(GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Milk',
        normalizedName: 'milk',
        quantity: 1,
        unit: 'L',
        normalizedUnit: 'l',
        category: GroceryCategory.dairy,
        createdAt: now,
      ));
      await repo.replaceGroceryItemsForWeek('2026-11-23', <GroceryItem>[]);
      expect(await repo.getGroceryItemsForWeek('2026-11-23'), isEmpty);
    });

    test('persists grocery contributions and flags accurately across reopen', () async {
      final GroceryItem item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Garlic',
        normalizedName: 'garlic',
        quantity: 4,
        unit: 'clove',
        normalizedUnit: 'clove',
        category: GroceryCategory.produce,
        isChecked: true,
        isEdited: true,
        contributions: const <GroceryContribution>[
          GroceryContribution(
            plannedMealId: 'm1',
            mealTitle: 'Pasta',
            dateKey: '2026-11-24',
            mealType: MealType.dinner,
            quantity: 4,
            unit: 'clove',
          ),
        ],
        createdAt: now,
      );
      await repo.saveGroceryItem(item);
      await helper.close();

      final DatabaseHelper reopenedHelper = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: p.join(tempDir.path, 'mealplan.db'),
      );
      final SqliteMealPlanRepository reopenedRepo = SqliteMealPlanRepository(
        reopenedHelper,
      );
      final GroceryItem loaded =
          (await reopenedRepo.getGroceryItemsForWeek('2026-11-23')).single;
      expect(loaded, item);
      await reopenedHelper.close();
    });
  });
}
