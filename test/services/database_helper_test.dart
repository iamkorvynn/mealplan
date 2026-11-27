import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplan/services/database_helper.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late Directory tempDir;
  late DatabaseHelper helper;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('mealplan_db_test_');
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      databasePath: p.join(tempDir.path, 'mealplan.db'),
    );
  });

  tearDown(() async {
    await helper.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('DatabaseHelper', () {
    test('creates all five required tables and enables foreign keys', () async {
      final Database db = await helper.database;
      final List<Map<String, Object?>> tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      final Set<String> tableNames =
          tables.map((Map<String, Object?> r) => r['name'] as String).toSet();

      expect(tableNames, containsAll(<String>[
        'recipes',
        'recipe_ingredients',
        'planned_meals',
        'grocery_items',
        'settings',
      ]));

      final List<Map<String, Object?>> fkPragma = await db.rawQuery(
        'PRAGMA foreign_keys',
      );
      expect(fkPragma.first['foreign_keys'], 1);
    });

    test('cascades delete from recipes to recipe_ingredients', () async {
      final Database db = await helper.database;
      final String now = DateTime(2026, 11, 27).toIso8601String();
      await db.insert('recipes', <String, Object?>{
        'id': 'r1',
        'name': 'Soup',
        'meal_type': 'lunch',
        'servings': 2,
        'notes': '',
        'is_favorite': 0,
        'created_at': now,
        'updated_at': now,
      });
      await db.insert('recipe_ingredients', <String, Object?>{
        'id': 'i1',
        'recipe_id': 'r1',
        'name': 'Carrot',
        'quantity': 2,
        'unit': 'pcs',
        'category': 'produce',
        'sort_order': 0,
      });

      await db.delete('recipes', where: 'id = ?', whereArgs: <Object?>['r1']);
      final List<Map<String, Object?>> remaining = await db.query(
        'recipe_ingredients',
      );
      expect(remaining, isEmpty);
    });

    test('returns same open database instance and supports close/reopen', () async {
      final Database db1 = await helper.database;
      final Database db2 = await helper.database;
      expect(identical(db1, db2), isTrue);

      await helper.close();
      final Database db3 = await helper.database;
      expect(db3.isOpen, isTrue);
    });
  });
}
