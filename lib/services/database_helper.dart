import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/category.dart';
import '../models/default_categories.dart';

/// Manages SQLite database creation, schema migrations, and lifecycle.
class DatabaseHelper {
  DatabaseHelper({
    DatabaseFactory? factory,
    String? overridePath,
  }) : _factory = factory ?? databaseFactory,
       _overridePath = overridePath;

  static const String databaseName = 'pocketplan.db';
  static const int databaseVersion = 1;

  final DatabaseFactory _factory;
  final String? _overridePath;
  Database? _database;

  /// Returns the open [Database] instance, initializing it if needed.
  Future<Database> get database async {
    final Database? existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    final String path =
        _overridePath ?? p.join(await getDatabasesPath(), databaseName);
    _database = await _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (Database db, int version) async {
          await _createSchema(db);
          await seedDefaultCategoriesIfEmpty(db);
        },
      ),
    );
    return _database!;
  }

  /// Closes the database connection if open.
  Future<void> close() async {
    final Database? existing = _database;
    if (existing != null && existing.isOpen) {
      await existing.close();
    }
    _database = null;
  }

  static Future<void> _createSchema(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE COLLATE NOCASE,
        color_value INTEGER NOT NULL,
        icon_code_point INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        is_fallback INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount_cents INTEGER NOT NULL,
        category_id INTEGER,
        date_iso TEXT NOT NULL,
        month_key TEXT NOT NULL,
        note TEXT,
        payment_method TEXT,
        created_at_ms INTEGER NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE category_budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month_key TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        limit_cents INTEGER NOT NULL,
        UNIQUE(month_key, category_id),
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE month_incomes (
        month_key TEXT PRIMARY KEY,
        base_income_cents INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_transactions_date ON transactions(date_iso)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_month ON transactions(month_key)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_category ON transactions(category_id)',
    );
    await db.execute(
      'CREATE INDEX idx_category_budgets_month ON category_budgets(month_key)',
    );
  }

  /// Seeds only the 9 default categories when the `categories` table is empty.
  static Future<void> seedDefaultCategoriesIfEmpty(DatabaseExecutor db) async {
    final List<Map<String, Object?>> countRows = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM categories',
    );
    final int count = (countRows.first['cnt'] as int?) ?? 0;
    if (count > 0) {
      return;
    }
    for (final BudgetCategory category in DefaultCategories.buildDefaults()) {
      await db.insert('categories', category.toMap());
    }
  }
}
