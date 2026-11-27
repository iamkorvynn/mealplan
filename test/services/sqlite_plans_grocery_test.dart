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
    tempDir = Directory.systemTemp.createTempSync('mealplan_sqlite_pg_');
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

  group('SqliteMealPlanRepository Plans, Grocery, and Settings', () {
    test('saves, batch-saves, and deletes planned meals', () async {
      final PlannedMeal m1 = PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-23',
        mealType: MealType.breakfast,
        customTitle: 'Oats',
        servings: 2,
        createdAt: now,
      );
      final PlannedMeal m2 = PlannedMeal(
        id: 'm2',
        dateKey: '2026-11-24',
        mealType: MealType.lunch,
        customTitle: 'Wrap',
        servings: 1,
        createdAt: now,
      );

      await repo.savePlannedMeals(<PlannedMeal>[m1, m2]);
      expect((await repo.getAllPlannedMeals()).length, 2);

      await repo.deletePlannedMeal('m1');
      final List<PlannedMeal> remaining = await repo.getAllPlannedMeals();
      expect(remaining.length, 1);
      expect(remaining.single, m2);
    });

    test('replaces, saves, and clears grocery items scoped by week', () async {
      final GroceryItem w1Item = GroceryItem(
        id: 'g1',
        weekStartKey: '2026-11-23',
        name: 'Spinach',
        normalizedName: 'spinach',
        quantity: 200,
        unit: 'g',
        normalizedUnit: 'g',
        category: GroceryCategory.produce,
        createdAt: now,
      );
      final GroceryItem w2Item = GroceryItem(
        id: 'g2',
        weekStartKey: '2026-11-30',
        name: 'Rice',
        normalizedName: 'rice',
        quantity: 1,
        unit: 'kg',
        normalizedUnit: 'kg',
        category: GroceryCategory.pantry,
        createdAt: now,
      );

      await repo.replaceGroceryItemsForWeek('2026-11-23', <GroceryItem>[w1Item]);
      await repo.saveGroceryItem(w2Item);

      expect(
        (await repo.getGroceryItemsForWeek('2026-11-23')).single,
        w1Item,
      );
      expect(
        (await repo.getGroceryItemsForWeek('2026-11-30')).single,
        w2Item,
      );

      await repo.clearGroceryItemsForWeek('2026-11-23');
      expect(await repo.getGroceryItemsForWeek('2026-11-23'), isEmpty);
      expect(
        (await repo.getGroceryItemsForWeek('2026-11-30')).length,
        1,
      );
    });

    test('persists and resets settings and clearAllData wipes everything', () async {
      expect(await repo.getSettings(), const AppSettings.defaults());

      const AppSettings custom = AppSettings(
        weekStartDay: DateTime.sunday,
        defaultServings: 5,
        themeMode: AppThemeMode.dark,
        notificationsEnabled: true,
        reminderHour: 8,
        reminderMinute: 15,
      );
      await repo.saveSettings(custom);
      expect(await repo.getSettings(), custom);

      await repo.savePlannedMeal(PlannedMeal(
        id: 'm1',
        dateKey: '2026-11-27',
        mealType: MealType.dinner,
        customTitle: 'Soup',
        createdAt: now,
      ));
      await repo.clearAllData();

      expect(await repo.getAllPlannedMeals(), isEmpty);
      expect(await repo.getAllRecipes(), isEmpty);
      expect(await repo.getSettings(), const AppSettings.defaults());
    });
  });
}
