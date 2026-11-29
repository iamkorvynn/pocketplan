import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/category_budget.dart';
import 'package:pocketplan/models/month_income.dart';
import 'package:pocketplan/services/budget_service.dart';
import 'package:pocketplan/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('BudgetService monthly isolation', () {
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

    test('isolates base income and category budgets per monthKey', () async {
      await service.setMonthBaseIncome('2026-10', 300000);
      await service.setMonthBaseIncome('2026-11', 420000);
      await service.setCategoryBudget('2026-10', 1, 50000);
      await service.setCategoryBudget('2026-11', 1, 65000);

      final MonthIncome? octIncome = await service.getMonthIncome('2026-10');
      final MonthIncome? novIncome = await service.getMonthIncome('2026-11');
      final MonthIncome? decIncome = await service.getMonthIncome('2026-12');

      expect(octIncome?.baseIncomeCents, 300000);
      expect(novIncome?.baseIncomeCents, 420000);
      expect(decIncome, isNull);

      final List<CategoryBudget> octBudgets = await service.getBudgetsForMonth(
        '2026-10',
      );
      final List<CategoryBudget> novBudgets = await service.getBudgetsForMonth(
        '2026-11',
      );
      expect(octBudgets.single.limitCents, 50000);
      expect(novBudgets.single.limitCents, 65000);
    });

    test('saveMonthSetup updates income and removes null/zero category limits', () async {
      await service.saveMonthSetup(
        monthKey: '2026-11',
        baseIncomeCents: 250000,
        categoryLimits: <int, int?>{
          1: 40000,
          2: 20000,
        },
      );

      await service.saveMonthSetup(
        monthKey: '2026-11',
        baseIncomeCents: 0,
        categoryLimits: <int, int?>{
          1: 45000,
          2: null,
        },
      );

      expect(await service.getMonthIncome('2026-11'), isNull);
      final List<CategoryBudget> budgets = await service.getBudgetsForMonth(
        '2026-11',
      );
      expect(budgets.length, 1);
      expect(budgets.single.categoryId, 1);
      expect(budgets.single.limitCents, 45000);
    });

    test('copyFromPreviousMonth copies income and limits only when previous data exists', () async {
      final bool emptyCopy = await service.copyFromPreviousMonth('2026-11');
      expect(emptyCopy, isFalse);

      await service.saveMonthSetup(
        monthKey: '2026-10',
        baseIncomeCents: 350000,
        categoryLimits: <int, int?>{
          1: 50000,
          3: 90000,
        },
      );

      final bool copied = await service.copyFromPreviousMonth('2026-11');
      expect(copied, isTrue);

      final MonthIncome? novIncome = await service.getMonthIncome('2026-11');
      expect(novIncome?.baseIncomeCents, 350000);
      final List<CategoryBudget> novBudgets = await service.getBudgetsForMonth(
        '2026-11',
      );
      expect(novBudgets.length, 2);
    });
  });
}
