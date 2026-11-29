import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/category_budget.dart';
import 'package:pocketplan/models/month_income.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/utils/budget_calculator.dart';

void main() {
  const List<BudgetCategory> categories = <BudgetCategory>[
    BudgetCategory(
      id: 1,
      name: 'Food',
      colorValue: 0xFF0D9488,
      iconCodePoint: 0xe532,
      sortOrder: 0,
    ),
    BudgetCategory(
      id: 2,
      name: 'Transport',
      colorValue: 0xFF2563EB,
      iconCodePoint: 0xe1d7,
      sortOrder: 1,
    ),
    BudgetCategory(
      id: 3,
      name: 'Other',
      colorValue: 0xFF64748B,
      iconCodePoint: 0xe148,
      isFallback: true,
      sortOrder: 2,
    ),
  ];

  group('BudgetCalculator stats edge cases', () {
    test('sixMonthTrend crosses year boundaries cleanly', () {
      final StatsOverview stats = BudgetCalculator.buildStatsOverview(
        selectedMonthKey: '2026-02',
        categories: categories,
        allTransactions: <BudgetTransaction>[
          BudgetTransaction(
            id: 1,
            type: TransactionType.expense,
            amountCents: 1000,
            categoryId: 1,
            date: DateTime(2025, 12, 20),
            createdAtMs: 1,
          ),
        ],
        allMonthIncomes: const <MonthIncome>[],
        allBudgets: const <CategoryBudget>[],
        now: DateTime(2026, 2, 10),
      );

      expect(
        stats.sixMonthTrend.map((e) => e.monthKey).toList(),
        <String>[
          '2025-09',
          '2025-10',
          '2025-11',
          '2025-12',
          '2026-01',
          '2026-02',
        ],
      );
      expect(stats.sixMonthTrend[3].spentCents, 1000);
    });

    test('computes negative savings rate when spending exceeds income', () {
      final StatsOverview stats = BudgetCalculator.buildStatsOverview(
        selectedMonthKey: '2026-11',
        categories: categories,
        allTransactions: <BudgetTransaction>[
          BudgetTransaction(
            id: 1,
            type: TransactionType.expense,
            amountCents: 150000,
            categoryId: 1,
            date: DateTime(2026, 11, 10),
            createdAtMs: 1,
          ),
        ],
        allMonthIncomes: const <MonthIncome>[
          MonthIncome(monthKey: '2026-11', baseIncomeCents: 100000),
        ],
        allBudgets: const <CategoryBudget>[],
        now: DateTime(2026, 11, 10),
      );

      expect(stats.savingsRate, -0.5);
      expect(stats.monthlyHistory.single.savedCents, -50000);
    });

    test('returns averageDailySpendCents 0 for future months and breaks category ties by sortOrder', () {
      final StatsOverview stats = BudgetCalculator.buildStatsOverview(
        selectedMonthKey: '2026-12',
        categories: categories,
        allTransactions: <BudgetTransaction>[
          BudgetTransaction(
            id: 1,
            type: TransactionType.expense,
            amountCents: 5000,
            categoryId: 2,
            date: DateTime(2026, 12, 1),
            createdAtMs: 1,
          ),
          BudgetTransaction(
            id: 2,
            type: TransactionType.expense,
            amountCents: 5000,
            categoryId: 1,
            date: DateTime(2026, 12, 2),
            createdAtMs: 2,
          ),
        ],
        allMonthIncomes: const <MonthIncome>[],
        allBudgets: const <CategoryBudget>[],
        now: DateTime(2026, 11, 29),
      );

      expect(stats.averageDailySpendCents, 0);
      expect(stats.topCategoriesOverall.first.category.id, 1);
      expect(stats.topCategoriesOverall.last.category.id, 2);
    });

    test('re-buckets transactions by custom monthStartDay in stats and history', () {
      final StatsOverview stats = BudgetCalculator.buildStatsOverview(
        selectedMonthKey: '2026-11',
        categories: categories,
        monthStartDay: 10,
        allTransactions: <BudgetTransaction>[
          // Dec 5 belongs to 2026-11 cycle when startDay=10
          BudgetTransaction(
            id: 1,
            type: TransactionType.expense,
            amountCents: 20000,
            categoryId: 1,
            date: DateTime(2026, 12, 5),
            createdAtMs: 1,
          ),
        ],
        allMonthIncomes: const <MonthIncome>[],
        allBudgets: const <CategoryBudget>[],
        now: DateTime(2026, 11, 19),
      );

      expect(stats.biggestExpense?.id, 1);
      // Nov 10..Nov 19 = 10 elapsed days -> 20000 ~/ 10 = 2000
      expect(stats.averageDailySpendCents, 2000);
      expect(stats.monthlyHistory.single.monthKey, '2026-11');
    });
  });
}
