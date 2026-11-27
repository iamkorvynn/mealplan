import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/constants.dart';

/// Manages SQLite database initialization and schema creation for MealPlan.
class DatabaseHelper {
  DatabaseHelper({
    DatabaseFactory? factory,
    String? databasePath,
  })  : _factory = factory,
        _databasePath = databasePath;

  final DatabaseFactory? _factory;
  final String? _databasePath;
  Database? _database;

  /// Opens or returns the active [Database] instance.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    final DatabaseFactory dbFactory = _factory ?? databaseFactory;
    final String resolvedPath = _databasePath ??
        p.join(await dbFactory.getDatabasesPath(), AppConstants.databaseName);

    _database = await dbFactory.openDatabase(
      resolvedPath,
      options: OpenDatabaseOptions(
        version: AppConstants.databaseVersion,
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
      ),
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE recipes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        prep_time_minutes INTEGER,
        servings INTEGER NOT NULL DEFAULT 2,
        notes TEXT NOT NULL DEFAULT '',
        is_favorite INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE recipe_ingredients (
        id TEXT PRIMARY KEY,
        recipe_id TEXT NOT NULL,
        name TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        category TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_recipe_ingredients_recipe_id ON recipe_ingredients (recipe_id)',
    );

    await db.execute('''
      CREATE TABLE planned_meals (
        id TEXT PRIMARY KEY,
        date_key TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        recipe_id TEXT,
        custom_title TEXT,
        notes TEXT NOT NULL DEFAULT '',
        servings INTEGER NOT NULL DEFAULT 2,
        created_at TEXT NOT NULL,
        FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE SET NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_planned_meals_date_key ON planned_meals (date_key)',
    );

    await db.execute('''
      CREATE TABLE grocery_items (
        id TEXT PRIMARY KEY,
        week_start_key TEXT NOT NULL,
        name TEXT NOT NULL,
        normalized_name TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        normalized_unit TEXT NOT NULL,
        category TEXT NOT NULL,
        is_checked INTEGER NOT NULL DEFAULT 0,
        is_manual INTEGER NOT NULL DEFAULT 0,
        is_edited INTEGER NOT NULL DEFAULT 0,
        contributions_json TEXT NOT NULL DEFAULT '[]',
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_grocery_items_week ON grocery_items (week_start_key)',
    );

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  /// Closes the open database connection if any.
  Future<void> close() async {
    final Database? db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
