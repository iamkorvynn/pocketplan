import 'package:sqflite/sqflite.dart';

import '../models/category_budget.dart';
import '../models/month_income.dart';
import '../utils/date_utils.dart';
import 'database_helper.dart';

/// Manages per-month base income and per-category budget limits in SQLite.
class BudgetService {
  BudgetService(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Loads the configured base income for [monthKey], or `null` if unset.
  Future<MonthIncome?> getMonthIncome(String monthKey) async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'month_incomes',
      where: 'month_key = ?',
      whereArgs: <Object?>[monthKey],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return MonthIncome.fromMap(rows.first);
  }

  /// Sets or clears (`<= 0`) the base monthly income for [monthKey].
  Future<void> setMonthBaseIncome(String monthKey, int baseIncomeCents) async {
    final Database db = await _dbHelper.database;
    await _upsertMonthIncome(db, monthKey, baseIncomeCents);
  }

  /// Returns all configured monthly base incomes.
  Future<List<MonthIncome>> getAllMonthIncomes() async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query('month_incomes');
    return rows.map(MonthIncome.fromMap).toList(growable: false);
  }

  /// Returns all category budget limits configured for [monthKey].
  Future<List<CategoryBudget>> getBudgetsForMonth(String monthKey) async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'category_budgets',
      where: 'month_key = ?',
      whereArgs: <Object?>[monthKey],
    );
    return rows.map(CategoryBudget.fromMap).toList(growable: false);
  }

  /// Returns all category budget limits across all months.
  Future<List<CategoryBudget>> getAllBudgets() async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query('category_budgets');
    return rows.map(CategoryBudget.fromMap).toList(growable: false);
  }

  /// Sets or clears (`null` or `<= 0`) a category's budget limit for [monthKey].
  Future<void> setCategoryBudget(
    String monthKey,
    int categoryId,
    int? limitCents,
  ) async {
    final Database db = await _dbHelper.database;
    await _upsertCategoryBudget(db, monthKey, categoryId, limitCents);
  }

  /// Atomically saves base income and category limits for [monthKey].
  Future<void> saveMonthSetup({
    required String monthKey,
    required int baseIncomeCents,
    required Map<int, int?> categoryLimits,
  }) async {
    final Database db = await _dbHelper.database;
    await db.transaction<void>((Transaction txn) async {
      await _upsertMonthIncome(txn, monthKey, baseIncomeCents);
      for (final MapEntry<int, int?> entry in categoryLimits.entries) {
        await _upsertCategoryBudget(txn, monthKey, entry.key, entry.value);
      }
    });
  }

  /// Copies base income and category budget limits from the previous month to
  /// [targetMonthKey]. Returns `true` if any values were found and copied.
  Future<bool> copyFromPreviousMonth(String targetMonthKey) async {
    final String prevKey = MonthDateUtils.previousMonthKey(targetMonthKey);
    final Database db = await _dbHelper.database;

    return db.transaction<bool>((Transaction txn) async {
      final List<Map<String, Object?>> prevIncomeRows = await txn.query(
        'month_incomes',
        where: 'month_key = ?',
        whereArgs: <Object?>[prevKey],
        limit: 1,
      );
      final List<Map<String, Object?>> prevBudgetRows = await txn.query(
        'category_budgets',
        where: 'month_key = ?',
        whereArgs: <Object?>[prevKey],
      );

      if (prevIncomeRows.isEmpty && prevBudgetRows.isEmpty) {
        return false;
      }

      if (prevIncomeRows.isNotEmpty) {
        final int prevIncome = prevIncomeRows.first['base_income_cents'] as int;
        await _upsertMonthIncome(txn, targetMonthKey, prevIncome);
      }
      for (final Map<String, Object?> row in prevBudgetRows) {
        final CategoryBudget budget = CategoryBudget.fromMap(row);
        await _upsertCategoryBudget(
          txn,
          targetMonthKey,
          budget.categoryId,
          budget.limitCents,
        );
      }
      return true;
    });
  }

  Future<void> _upsertMonthIncome(
    DatabaseExecutor db,
    String monthKey,
    int baseIncomeCents,
  ) async {
    if (baseIncomeCents <= 0) {
      await db.delete(
        'month_incomes',
        where: 'month_key = ?',
        whereArgs: <Object?>[monthKey],
      );
      return;
    }
    await db.insert(
      'month_incomes',
      MonthIncome(
        monthKey: monthKey,
        baseIncomeCents: baseIncomeCents,
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _upsertCategoryBudget(
    DatabaseExecutor db,
    String monthKey,
    int categoryId,
    int? limitCents,
  ) async {
    if (limitCents == null || limitCents <= 0) {
      await db.delete(
        'category_budgets',
        where: 'month_key = ? AND category_id = ?',
        whereArgs: <Object?>[monthKey, categoryId],
      );
      return;
    }
    await db.insert(
      'category_budgets',
      CategoryBudget(
        monthKey: monthKey,
        categoryId: categoryId,
        limitCents: limitCents,
      ).toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
