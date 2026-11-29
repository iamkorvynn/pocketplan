import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/category_budget.dart';
import 'package:pocketplan/services/budget_service.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('BudgetService edge cases', () {
    late DatabaseHelper helper;
    late BudgetService service;

    setUp(() {
      helper = DatabaseHelper(
        factory: databaseFactoryFfi,
        overridePath: inMemoryDatabasePath,
      );
      service = BudgetService(helper);
    });

    tearDown(() async {
      await helper.close();
    });

    test('overwrites existing category budget limit without duplicating rows', () async {
      await service.setCategoryBudget('2026-11', 1, 20000);
      await service.setCategoryBudget('2026-11', 1, 35000);

      final List<CategoryBudget> budgets = await service.getBudgetsForMonth(
        '2026-11',
      );
      expect(budgets.length, 1);
      expect(budgets.single.limitCents, 35000);
    });

    test('clearing base income to 0 deletes month_incomes row', () async {
      await service.setMonthBaseIncome('2026-11', 150000);
      expect((await service.getAllMonthIncomes()).length, 1);

      await service.setMonthBaseIncome('2026-11', 0);
      expect(await service.getAllMonthIncomes(), isEmpty);
    });

    test('copyFromPreviousMonth handles income-only previous month and year boundary', () async {
      await service.setMonthBaseIncome('2025-12', 400000);
      final bool copied = await service.copyFromPreviousMonth('2026-01');
      expect(copied, isTrue);

      final income = await service.getMonthIncome('2026-01');
      expect(income?.baseIncomeCents, 400000);
      expect(await service.getBudgetsForMonth('2026-01'), isEmpty);
    });

    test('getAllBudgets returns limits across multiple months', () async {
      await service.setCategoryBudget('2026-10', 1, 10000);
      await service.setCategoryBudget('2026-11', 2, 20000);
      expect((await service.getAllBudgets()).length, 2);
    });
  });
}
