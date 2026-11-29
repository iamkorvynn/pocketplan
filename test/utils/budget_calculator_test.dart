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
}
