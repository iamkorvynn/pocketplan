import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category.dart';
import '../models/default_categories.dart';
import 'database_helper.dart';

/// CRUD operations for spending categories and safe deletion reassignment.
class CategoryService {
  CategoryService(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Returns all categories ordered by `sort_order ASC, id ASC`.
  Future<List<BudgetCategory>> getCategories() async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'categories',
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(BudgetCategory.fromMap).toList(growable: false);
  }

  /// Creates a new custom spending category.
  Future<BudgetCategory> createCategory({
    required String name,
    required int colorValue,
    required int iconCodePoint,
  }) async {
    final Database db = await _dbHelper.database;
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Category name cannot be empty');
    }

    final List<Map<String, Object?>> maxRows = await db.rawQuery(
      'SELECT COALESCE(MAX(sort_order), -1) AS max_order FROM categories',
    );
    final int nextOrder = ((maxRows.first['max_order'] as int?) ?? -1) + 1;

    final BudgetCategory candidate = BudgetCategory(
      name: trimmed,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
      isDefault: false,
      isFallback: false,
      sortOrder: nextOrder,
    );
    final int id = await db.insert('categories', candidate.toMap());
    return candidate.copyWith(id: id);
  }

  /// Updates an existing category's name, color, or icon.
  Future<BudgetCategory> updateCategory(BudgetCategory category) async {
    if (category.id == null) {
      throw ArgumentError('Cannot update a category without an id');
    }
    final String trimmed = category.name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Category name cannot be empty');
    }
    final Database db = await _dbHelper.database;
    final BudgetCategory sanitized = category.copyWith(name: trimmed);
    await db.update(
      'categories',
      <String, Object?>{
        'name': sanitized.name,
        'color_value': sanitized.colorValue,
        'icon_code_point': sanitized.iconCodePoint,
      },
      where: 'id = ?',
      whereArgs: <Object?>[sanitized.id],
    );
    return sanitized;
  }

  /// Deletes [categoryId] and moves all of its transactions to `Other`.
  ///
  /// Throws [StateError] if attempting to delete the protected `Other` category.
  Future<int> deleteCategory(int categoryId) async {
    final Database db = await _dbHelper.database;
    return db.transaction<int>((Transaction txn) async {
      final List<Map<String, Object?>> targetRows = await txn.query(
        'categories',
        where: 'id = ?',
        whereArgs: <Object?>[categoryId],
      );
      if (targetRows.isEmpty) {
        return 0;
      }
      final BudgetCategory target = BudgetCategory.fromMap(targetRows.first);
      if (target.isFallback) {
        throw StateError('The Other category cannot be deleted.');
      }

      final int otherId = await _ensureFallbackOtherId(txn);
      final int movedCount = await txn.update(
        'transactions',
        <String, Object?>{'category_id': otherId},
        where: 'category_id = ?',
        whereArgs: <Object?>[categoryId],
      );
      await txn.delete(
        'category_budgets',
        where: 'category_id = ?',
        whereArgs: <Object?>[categoryId],
      );
      await txn.delete(
        'categories',
        where: 'id = ?',
        whereArgs: <Object?>[categoryId],
      );
      return movedCount;
    });
  }

  Future<int> _ensureFallbackOtherId(DatabaseExecutor db) async {
    final List<Map<String, Object?>> fallbackRows = await db.query(
      'categories',
      where: 'is_fallback = 1',
      limit: 1,
    );
    if (fallbackRows.isNotEmpty) {
      return fallbackRows.first['id'] as int;
    }
    final List<Map<String, Object?>> namedRows = await db.query(
      'categories',
      where: 'name = ? COLLATE NOCASE',
      whereArgs: <Object?>[DefaultCategories.fallbackName],
      limit: 1,
    );
    if (namedRows.isNotEmpty) {
      final int id = namedRows.first['id'] as int;
      await db.update(
        'categories',
        <String, Object?>{'is_fallback': 1},
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      return id;
    }
    return db.insert(
      'categories',
      BudgetCategory(
        name: DefaultCategories.fallbackName,
        colorValue: 0xFF64748B,
        iconCodePoint: Icons.category_outlined.codePoint,
        isDefault: true,
        isFallback: true,
        sortOrder: 99,
      ).toMap(),
    );
  }
}
