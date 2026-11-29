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
      name: 'Other',
      colorValue: 0xFF64748B,
      iconCodePoint: 0xe148,
      isFallback: true,
      sortOrder: 1,
    ),
  ];

  group('BudgetCalculator exact integer-cents precision', () {
    final List<({int a, int b, int limit, bool expectWarn, bool expectOver})>
        cases =
        <({int a, int b, int limit, bool expectWarn, bool expectOver})>[
      (a: 4999, b: 2999, limit: 10000, expectWarn: false, expectOver: false),
      (a: 5000, b: 3000, limit: 10000, expectWarn: true, expectOver: false),
      (a: 5000, b: 4999, limit: 10000, expectWarn: true, expectOver: false),
      (a: 5000, b: 5000, limit: 10000, expectWarn: false, expectOver: true),
      (a: 1999, b: 1999, limit: 5000, expectWarn: false, expectOver: false),
      (a: 2000, b: 2000, limit: 5000, expectWarn: true, expectOver: false),
      (a: 19, b: 19, limit: 39, expectWarn: true, expectOver: false),
      (a: 19, b: 20, limit: 39, expectWarn: false, expectOver: true),
    ];

    for (final c in cases) {
      test('sums ${c.a} + ${c.b} vs ${c.limit} without float drift', () {
        final MonthSummary summary = BudgetCalculator.buildMonthSummary(
          monthKey: '2026-11',
          categories: categories,
          budgets: <CategoryBudget>[
            CategoryBudget(
              monthKey: '2026-11',
              categoryId: 1,
              limitCents: c.limit,
            ),
          ],
          transactions: <BudgetTransaction>[
            BudgetTransaction(
              id: 1,
              type: TransactionType.expense,
              amountCents: c.a,
              categoryId: 1,
              date: DateTime(2026, 11, 10),
              createdAtMs: 1,
            ),
            BudgetTransaction(
              id: 2,
              type: TransactionType.expense,
              amountCents: c.b,
              categoryId: 1,
              date: DateTime(2026, 11, 11),
              createdAtMs: 2,
            ),
          ],
        );

        expect(summary.totalSpentCents, c.a + c.b);
        expect(summary.warningAlerts.isNotEmpty, c.expectWarn);
        expect(summary.criticalAlerts.isNotEmpty, c.expectOver);
      });
    }
  });
}
