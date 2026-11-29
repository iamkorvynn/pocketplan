import 'package:sqflite/sqflite.dart';

import '../models/budget_transaction.dart';
import '../models/transaction_type.dart';
import '../utils/date_utils.dart';
import 'database_helper.dart';

/// CRUD and cycle-scoped queries for income and expense transactions.
class TransactionService {
  TransactionService(this._dbHelper);

  final DatabaseHelper _dbHelper;

  /// Inserts a new transaction and returns it with its assigned row id.
  Future<BudgetTransaction> addTransaction(BudgetTransaction tx) async {
    if (tx.amountCents <= 0) {
      throw ArgumentError('Transaction amount must be positive');
    }
    if (tx.type == TransactionType.expense && tx.categoryId == null) {
      throw ArgumentError('Expense transactions require a categoryId');
    }
    final Database db = await _dbHelper.database;
    final int id = await db.insert('transactions', tx.toMap());
    return tx.copyWith(id: id);
  }

  /// Updates an existing transaction by its [BudgetTransaction.id].
  Future<BudgetTransaction> updateTransaction(BudgetTransaction tx) async {
    if (tx.id == null) {
      throw ArgumentError('Cannot update a transaction without an id');
    }
    if (tx.amountCents <= 0) {
      throw ArgumentError('Transaction amount must be positive');
    }
    if (tx.type == TransactionType.expense && tx.categoryId == null) {
      throw ArgumentError('Expense transactions require a categoryId');
    }
    final Database db = await _dbHelper.database;
    final Map<String, Object?> data = tx.toMap()..remove('id');
    await db.update(
      'transactions',
      data,
      where: 'id = ?',
      whereArgs: <Object?>[tx.id],
    );
    return tx;
  }

  /// Deletes the transaction with [id]. Returns the number of deleted rows.
  Future<int> deleteTransaction(int id) async {
    final Database db = await _dbHelper.database;
    return db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  /// Returns all transactions in the inclusive `[start, end]` date range.
  Future<List<BudgetTransaction>> getTransactionsForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'transactions',
      where: 'date_iso >= ? AND date_iso <= ?',
      whereArgs: <Object?>[
        MonthDateUtils.toIsoDate(start),
        MonthDateUtils.toIsoDate(end),
      ],
      orderBy: 'date_iso DESC, created_at_ms DESC, id DESC',
    );
    return rows.map(BudgetTransaction.fromMap).toList(growable: false);
  }

  /// Returns all transactions belonging to [monthKey] under [monthStartDay].
  Future<List<BudgetTransaction>> getTransactionsForCycle(
    String monthKey, {
    int monthStartDay = 1,
  }) {
    final ({DateTime start, DateTime end}) range =
        MonthDateUtils.cycleRangeForMonth(
          monthKey,
          monthStartDay: monthStartDay,
        );
    return getTransactionsForDateRange(range.start, range.end);
  }

  /// Returns expense transactions for [categoryId] within [monthKey]'s cycle.
  Future<List<BudgetTransaction>> getTransactionsForCategoryInCycle(
    int categoryId,
    String monthKey, {
    int monthStartDay = 1,
  }) async {
    final ({DateTime start, DateTime end}) range =
        MonthDateUtils.cycleRangeForMonth(
          monthKey,
          monthStartDay: monthStartDay,
        );
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'transactions',
      where:
          'type = ? AND category_id = ? AND date_iso >= ? AND date_iso <= ?',
      whereArgs: <Object?>[
        TransactionType.expense.dbValue,
        categoryId,
        MonthDateUtils.toIsoDate(range.start),
        MonthDateUtils.toIsoDate(range.end),
      ],
      orderBy: 'date_iso DESC, created_at_ms DESC, id DESC',
    );
    return rows.map(BudgetTransaction.fromMap).toList(growable: false);
  }

  /// Returns every stored transaction, ordered newest first.
  Future<List<BudgetTransaction>> getAllTransactions() async {
    final Database db = await _dbHelper.database;
    final List<Map<String, Object?>> rows = await db.query(
      'transactions',
      orderBy: 'date_iso DESC, created_at_ms DESC, id DESC',
    );
    return rows.map(BudgetTransaction.fromMap).toList(growable: false);
  }
}
