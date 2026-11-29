import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('DatabaseHelper', () {
    late DatabaseHelper helper;

    setUp(() {
      helper = DatabaseHelper(
        factory: databaseFactoryFfi,
        overridePath: inMemoryDatabasePath,
      );
    });

    tearDown(() async {
      await helper.close();
    });

    test('seeds only the 9 default categories and starts completely empty of financial data', () async {
      final Database db = await helper.database;

      final List<Map<String, Object?>> categories = await db.query(
        'categories',
        orderBy: 'sort_order ASC',
      );
      expect(categories.length, 9);
      expect(categories.first['name'], 'Food');
      expect(categories.last['name'], 'Other');
      expect(categories.last['is_fallback'], 1);

      final List<Map<String, Object?>> txRows = await db.query('transactions');
      final List<Map<String, Object?>> budgetRows = await db.query(
        'category_budgets',
      );
      final List<Map<String, Object?>> incomeRows = await db.query(
        'month_incomes',
      );
      expect(txRows, isEmpty);
      expect(budgetRows, isEmpty);
      expect(incomeRows, isEmpty);
    });

    test('seedDefaultCategoriesIfEmpty does not duplicate existing categories', () async {
      final Database db = await helper.database;
      await DatabaseHelper.seedDefaultCategoriesIfEmpty(db);
      final List<Map<String, Object?>> categories = await db.query('categories');
      expect(categories.length, 9);
    });
  });
}
