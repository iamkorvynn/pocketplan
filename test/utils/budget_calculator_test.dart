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
      name: 'Shopping',
      colorValue: 0xFFDB2777,
      iconCodePoint: 0xe59c,
      sortOrder: 2,
    ),
    BudgetCategory(
      id: 4,
      name: 'Other',
      colorValue: 0xFF64748B,
      iconCodePoint: 0xe148,
      isFallback: true,
      sortOrder: 3,
    ),
  ];

  group('BudgetCalculator.buildMonthSummary', () {
    test('aggregates base income, income entries, spending, and recent list', () {
      final MonthSummary summary = BudgetCalculator.buildMonthSummary(
        monthKey: '2026-11',
        categories: categories,
        baseIncome: const MonthIncome(
          monthKey: '2026-11',
          baseIncomeCents: 300000,
        ),
        budgets: const <CategoryBudget>[
          CategoryBudget(monthKey: '2026-11', categoryId: 1, limitCents: 50000),
          CategoryBudget(monthKey: '2026-11', categoryId: 2, limitCents: 20000),
        ],
        transactions: <BudgetTransaction>[
          BudgetTransaction(
            id: 1,
            type: TransactionType.income,
            amountCents: 50000,
            date: DateTime(2026, 11, 2),
            note: 'Freelance',
            createdAtMs: 100,
          ),
          BudgetTransaction(
            id: 2,
            type: TransactionType.expense,
            amountCents: 12000,
            categoryId: 1,
            date: DateTime(2026, 11, 5),
            note: 'Groceries',
            createdAtMs: 200,
          ),
          BudgetTransaction(
            id: 3,
            type: TransactionType.expense,
            amountCents: 8000,
            categoryId: 2,
            date: DateTime(2026, 11, 10),
            note: 'Metro',
            createdAtMs: 300,
          ),
        ],
      );

      expect(summary.baseIncomeCents, 300000);
      expect(summary.incomeEntriesCents, 50000);
      expect(summary.totalIncomeCents, 350000);
      expect(summary.totalSpentCents, 20000);
      expect(summary.moneyLeftCents, 330000);
      expect(summary.totalBudgetLimitCents, 70000);
      expect(summary.alerts, isEmpty);
      expect(summary.recentTransactions.first.id, 3);
    });

    test('triggers 80% warning and 100% over-budget alerts only for limited categories', () {
      final MonthSummary summary = BudgetCalculator.buildMonthSummary(
        monthKey: '2026-11',
        categories: categories,
        budgets: const <CategoryBudget>[
          // 80% threshold -> warning
          CategoryBudget(monthKey: '2026-11', categoryId: 1, limitCents: 10000),
          // 120% threshold -> overBudget100
          CategoryBudget(monthKey: '2026-11', categoryId: 2, limitCents: 10000),
          // 79% threshold -> no alert
          CategoryBudget(monthKey: '2026-11', categoryId: 3, limitCents: 10000),
          // category 4 (Other) has NO limit -> unlimited, no alert
        ],
        transactions: <BudgetTransaction>[
          BudgetTransaction(
            id: 1,
            type: TransactionType.expense,
            amountCents: 8000,
            categoryId: 1,
            date: DateTime(2026, 11, 1),
            createdAtMs: 1,
          ),
          BudgetTransaction(
            id: 2,
            type: TransactionType.expense,
            amountCents: 12000,
            categoryId: 2,
            date: DateTime(2026, 11, 2),
            createdAtMs: 2,
          ),
          BudgetTransaction(
            id: 3,
            type: TransactionType.expense,
            amountCents: 7900,
            categoryId: 3,
            date: DateTime(2026, 11, 3),
            createdAtMs: 3,
          ),
          BudgetTransaction(
            id: 4,
            type: TransactionType.expense,
            amountCents: 500000,
            categoryId: 4,
            date: DateTime(2026, 11, 4),
            createdAtMs: 4,
          ),
        ],
      );

      expect(summary.alerts.length, 2);
      expect(summary.alerts[0].category.id, 2);
      expect(summary.alerts[0].severity, AlertSeverity.overBudget100);
      expect(summary.alerts[1].category.id, 1);
      expect(summary.alerts[1].severity, AlertSeverity.warning80);
      expect(summary.criticalAlerts.length, 1);
      expect(summary.warningAlerts.length, 1);
    });
  });

  group('BudgetCalculator.buildStatsOverview', () {
    test('computes 6-month trend, top categories, daily avg, biggest expense, and history', () {
      final StatsOverview stats = BudgetCalculator.buildStatsOverview(
        selectedMonthKey: '2026-11',
        categories: categories,
        allMonthIncomes: const <MonthIncome>[
          MonthIncome(monthKey: '2026-11', baseIncomeCents: 200000),
          MonthIncome(monthKey: '2026-09', baseIncomeCents: 180000),
        ],
        allBudgets: const <CategoryBudget>[
          CategoryBudget(monthKey: '2026-10', categoryId: 1, limitCents: 10000),
        ],
        allTransactions: <BudgetTransaction>[
          BudgetTransaction(
            id: 1,
            type: TransactionType.expense,
            amountCents: 10000,
            categoryId: 1,
            date: DateTime(2026, 6, 15),
            createdAtMs: 1,
          ),
          BudgetTransaction(
            id: 2,
            type: TransactionType.expense,
            amountCents: 30000,
            categoryId: 2,
            date: DateTime(2026, 9, 10),
            createdAtMs: 2,
          ),
          BudgetTransaction(
            id: 3,
            type: TransactionType.expense,
            amountCents: 25000,
            categoryId: 1,
            date: DateTime(2026, 11, 5),
            createdAtMs: 3,
          ),
          BudgetTransaction(
            id: 4,
            type: TransactionType.expense,
            amountCents: 15000,
            categoryId: 1,
            date: DateTime(2026, 11, 10),
            createdAtMs: 4,
          ),
          BudgetTransaction(
            id: 5,
            type: TransactionType.income,
            amountCents: 50000,
            date: DateTime(2026, 11, 12),
            createdAtMs: 5,
          ),
        ],
        now: DateTime(2026, 11, 20),
      );

      expect(stats.sixMonthTrend.length, 6);
      expect(stats.sixMonthTrend.first.monthKey, '2026-06');
      expect(stats.sixMonthTrend.first.spentCents, 10000);
      expect(stats.sixMonthTrend.last.monthKey, '2026-11');
      expect(stats.sixMonthTrend.last.spentCents, 40000);
      expect(stats.sixMonthTrend.last.incomeCents, 250000);

      // Total Food = 10000 + 25000 + 15000 = 50000; Transport = 30000
      expect(stats.topCategoriesOverall.length, 2);
      expect(stats.topCategoriesOverall[0].category.name, 'Food');
      expect(stats.topCategoriesOverall[0].spentCents, 50000);
      expect(stats.topCategoriesOverall[1].category.name, 'Transport');
      expect(stats.topCategoriesOverall[1].spentCents, 30000);

      // Nov 1..Nov 20 = 20 elapsed days; 40000 ~/ 20 = 2000
      expect(stats.averageDailySpendCents, 2000);
      expect(stats.biggestExpense?.id, 3);
      // Income 250000, Spent 40000 -> savings rate 210000 / 250000 = 0.84
      expect(stats.savingsRate, closeTo(0.84, 0.0001));
      expect(stats.totalOverallSpentCents, 80000);

      // Active months newest first: 2026-11, 2026-10 (budget), 2026-09, 2026-06
      expect(
        stats.monthlyHistory.map((MonthlyHistoryEntry e) => e.monthKey).toList(),
        <String>['2026-11', '2026-10', '2026-09', '2026-06'],
      );
      expect(stats.monthlyHistory.first.savedCents, 210000);
    });

    test('handles empty database state gracefully', () {
      final StatsOverview empty = BudgetCalculator.buildStatsOverview(
        selectedMonthKey: '2026-11',
        categories: categories,
        allTransactions: const <BudgetTransaction>[],
        allMonthIncomes: const <MonthIncome>[],
        allBudgets: const <CategoryBudget>[],
        now: DateTime(2026, 11, 29),
      );

      expect(empty.sixMonthTrend.length, 6);
      expect(empty.sixMonthTrend.every((MonthlyTrendPoint p) => p.spentCents == 0), isTrue);
      expect(empty.topCategoriesOverall, isEmpty);
      expect(empty.averageDailySpendCents, 0);
      expect(empty.savingsRate, isNull);
      expect(empty.biggestExpense, isNull);
      expect(empty.monthlyHistory, isEmpty);
    });
  });
}
