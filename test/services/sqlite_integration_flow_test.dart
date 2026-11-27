import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/models/models.dart';
import 'package:mealplan/services/database_helper.dart';
import 'package:mealplan/services/meal_plan_controller.dart';
import 'package:mealplan/services/notification_service.dart';
import 'package:mealplan/services/sqlite_meal_plan_repository.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late Directory tempDir;
  late String dbPath;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('mealplan_e2e_sqlite_');
    dbPath = p.join(tempDir.path, 'mealplan.db');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  MealPlanController makeController(DatabaseHelper helper) {
    return MealPlanController(
      repository: SqliteMealPlanRepository(helper),
      reminderScheduler: NoOpReminderScheduler(),
      clock: () => DateTime(2026, 11, 27, 9, 0),
    );
  }

  group('SQLite + MealPlanController integration flow', () {
    test('persists recipes across controller reload', () async {
      final DatabaseHelper h1 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c1 = makeController(h1);
      await c1.load();
      await c1.addRecipe(
        name: 'SQLite Curry',
        mealType: MealType.dinner,
        servings: 3,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Chickpeas',
            quantity: 2,
            unit: 'can',
            category: GroceryCategory.pantry,
          ),
        ],
      );
      await h1.close();

      final DatabaseHelper h2 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c2 = makeController(h2);
      await c2.load();
      expect(c2.recipes.single.name, 'SQLite Curry');
      expect(c2.recipes.single.ingredients.single.quantity, 2);
      await h2.close();
    });

    test('persists planned meals and generated grocery items across reload', () async {
      final DatabaseHelper h1 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c1 = makeController(h1);
      await c1.load();
      final Recipe rec = await c1.addRecipe(
        name: 'Lentil Soup',
        mealType: MealType.lunch,
        servings: 2,
        ingredients: const <Ingredient>[
          Ingredient(
            name: 'Lentils',
            quantity: 1,
            unit: 'cup',
            category: GroceryCategory.pantry,
          ),
        ],
      );
      await c1.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.lunch,
        recipeId: rec.id,
        servings: 4,
      );
      await c1.toggleGroceryItemChecked(c1.groceryItems.single);
      await h1.close();

      final DatabaseHelper h2 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c2 = makeController(h2);
      await c2.load();
      expect(c2.selectedWeekMeals.length, 1);
      expect(c2.groceryItems.single.quantity, 2);
      expect(c2.groceryItems.single.isChecked, isTrue);
      await h2.close();
    });

    test('persists settings across reload', () async {
      final DatabaseHelper h1 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c1 = makeController(h1);
      await c1.load();
      await c1.updateSettings(
        const AppSettings(
          weekStartDay: DateTime.sunday,
          defaultServings: 4,
          themeMode: AppThemeMode.dark,
        ),
      );
      await h1.close();

      final DatabaseHelper h2 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c2 = makeController(h2);
      await c2.load();
      expect(c2.settings.weekStartDay, DateTime.sunday);
      expect(c2.settings.defaultServings, 4);
      expect(c2.settings.themeMode, AppThemeMode.dark);
      await h2.close();
    });

    test('clearAllData removes all SQLite records across reload', () async {
      final DatabaseHelper h1 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c1 = makeController(h1);
      await c1.load();
      await c1.addRecipe(
        name: 'Temp Recipe',
        mealType: MealType.snack,
        servings: 1,
        ingredients: const <Ingredient>[],
      );
      await c1.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.snack,
        customTitle: 'Temp Snack',
      );
      await c1.clearAllData();
      await h1.close();

      final DatabaseHelper h2 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c2 = makeController(h2);
      await c2.load();
      expect(c2.recipes, isEmpty);
      expect(c2.plannedMeals, isEmpty);
      expect(c2.groceryItems, isEmpty);
      expect(c2.settings, const AppSettings.defaults());
      await h2.close();
    });

    test('copyWeekPlan persists copied meals to SQLite', () async {
      final DatabaseHelper h1 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c1 = makeController(h1);
      await c1.load();
      await c1.addPlannedMeal(
        dateKey: '2026-11-16',
        mealType: MealType.dinner,
        customTitle: 'Monday Tacos',
      );
      await c1.copyWeekPlan(
        sourceWeekStart: DateTime(2026, 11, 16),
        targetWeekStart: DateTime(2026, 11, 23),
      );
      await h1.close();

      final DatabaseHelper h2 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c2 = makeController(h2);
      await c2.load();
      expect(
        c2.mealForSlot('2026-11-23', MealType.dinner)?.customTitle,
        'Monday Tacos',
      );
      await h2.close();
    });

    test('saveCustomMealAsRecipe persists recipe and updates planned_meal link', () async {
      final DatabaseHelper h1 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c1 = makeController(h1);
      await c1.load();
      final PlannedMeal meal = await c1.addPlannedMeal(
        dateKey: '2026-11-27',
        mealType: MealType.lunch,
        customTitle: 'Pita Wrap',
      );
      await c1.saveCustomMealAsRecipe(meal);
      await h1.close();

      final DatabaseHelper h2 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c2 = makeController(h2);
      await c2.load();
      expect(c2.recipes.single.name, 'Pita Wrap');
      expect(
        c2.mealForSlot('2026-11-27', MealType.lunch)?.recipeId,
        c2.recipes.single.id,
      );
      await h2.close();
    });

    test('clearWeekPlan removes only selected week meals in SQLite', () async {
      final DatabaseHelper h1 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c1 = makeController(h1);
      await c1.load();
      await c1.addPlannedMeal(
        dateKey: '2026-11-25',
        mealType: MealType.dinner,
        customTitle: 'Drop Me',
      );
      await c1.addPlannedMeal(
        dateKey: '2026-12-02',
        mealType: MealType.dinner,
        customTitle: 'Keep Me',
      );
      await c1.clearWeekPlan(DateTime(2026, 11, 23));
      await h1.close();

      final DatabaseHelper h2 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c2 = makeController(h2);
      await c2.load();
      expect(c2.plannedMeals.single.customTitle, 'Keep Me');
      await h2.close();
    });

    test('setAllGroceryItemsChecked persists check-all state in SQLite', () async {
      final DatabaseHelper h1 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c1 = makeController(h1);
      await c1.load();
      await c1.addManualGroceryItem(name: 'Tea', quantity: 1, unit: 'box');
      await c1.addManualGroceryItem(name: 'Honey', quantity: 1, unit: 'jar');
      await c1.setAllGroceryItemsChecked(true);
      await h1.close();

      final DatabaseHelper h2 = DatabaseHelper(
        factory: databaseFactoryFfi,
        databasePath: dbPath,
      );
      final MealPlanController c2 = makeController(h2);
      await c2.load();
      expect(c2.checkedGroceryCount, 2);
      await h2.close();
    });
  });
}
