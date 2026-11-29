import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/category_budget.dart';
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

  group('BudgetCalculator alerts and summary edge cases', () {
    test('ignores budgets belonging to other months', () {
      final MonthSummary summary = BudgetCalculator.buildMonthSummary(
        monthKey: '2026-11',
        categories: categories,
        budgets: const <CategoryBudget>[
          CategoryBudget(monthKey: '2026-10', categoryId: 1, limitCents: 100),
        ],
        transactions: <BudgetTransaction>[
          BudgetTransaction(
            id: 1,
            type: TransactionType.expense,
            amountCents: 50000,
            categoryId: 1,
            date: DateTime(2026, 11, 5),
            createdAtMs: 1,
          ),
        ],
      );

      expect(summary.totalBudgetLimitCents, 0);
      expect(summary.alerts, isEmpty);
    });

    test('routes orphaned expense categoryId to Other fallback category', () {
      final MonthSummary summary = BudgetCalculator.buildMonthSummary(
        monthKey: '2026-11',
        categories: categories,
        budgets: const <CategoryBudget>[],
        transactions: <BudgetTransaction>[
          BudgetTransaction(
            id: 1,
            type: TransactionType.expense,
            amountCents: 4500,
            categoryId: 999,
            date: DateTime(2026, 11, 5),
            createdAtMs: 1,
          ),
        ],
      );

      final CategorySpendStatus otherStatus = summary.categoryStatuses
          .firstWhere((CategorySpendStatus s) => s.category.isFallback);
      expect(otherStatus.spentCents, 4500);
      expect(otherStatus.transactionCount, 1);
    });

    test('sorts alerts with overBudget100 before warning80 and descending ratio', () {
      final MonthSummary summary = BudgetCalculator.buildMonthSummary(
        monthKey: '2026-11',
        categories: categories,
        budgets: const <CategoryBudget>[
          CategoryBudget(monthKey: '2026-11', categoryId: 1, limitCents: 10000),
          CategoryBudget(monthKey: '2026-11', categoryId: 2, limitCents: 10000),
          CategoryBudget(monthKey: '2026-11', categoryId: 3, limitCents: 10000),
        ],
        transactions: <BudgetTransaction>[
          BudgetTransaction(
            id: 1,
            type: TransactionType.expense,
            amountCents: 8500,
            categoryId: 1,
            date: DateTime(2026, 11, 1),
            createdAtMs: 1,
          ),
          BudgetTransaction(
            id: 2,
            type: TransactionType.expense,
            amountCents: 11000,
            categoryId: 2,
            date: DateTime(2026, 11, 2),
            createdAtMs: 2,
          ),
          BudgetTransaction(
            id: 3,
            type: TransactionType.expense,
            amountCents: 15000,
            categoryId: 3,
            date: DateTime(2026, 11, 3),
            createdAtMs: 3,
          ),
        ],
      );

      expect(summary.alerts.length, 3);
      expect(summary.alerts[0].category.id, 3);
      expect(summary.alerts[1].category.id, 2);
      expect(summary.alerts[2].category.id, 1);
    });

    test('respects recentLimit parameter and orders by date then createdAtMs', () {
      final List<BudgetTransaction> txs = List<BudgetTransaction>.generate(
        8,
        (int i) => BudgetTransaction(
          id: i + 1,
          type: TransactionType.expense,
          amountCents: 100 * (i + 1),
          categoryId: 1,
          date: DateTime(2026, 11, 10),
          createdAtMs: 1000 + i,
        ),
      );

      final MonthSummary summary = BudgetCalculator.buildMonthSummary(
        monthKey: '2026-11',
        categories: categories,
        transactions: txs,
        budgets: const <CategoryBudget>[],
        recentLimit: 3,
      );

      expect(summary.recentTransactions.length, 3);
      expect(summary.recentTransactions.map((e) => e.id).toList(), <int>[8, 7, 6]);
    });
  });
}
