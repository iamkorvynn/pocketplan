import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';

void main() {
  const BudgetCategory cat = BudgetCategory(
    id: 1,
    name: 'Food',
    colorValue: 0xFF0D9488,
    iconCodePoint: 0xe532,
  );

  group('CategorySpendStatus integer threshold edge cases', () {
    final List<({int spent, int limit, bool warning, bool over})> cases =
        <({int spent, int limit, bool warning, bool over})>[
      (spent: 0, limit: 100, warning: false, over: false),
      (spent: 79, limit: 100, warning: false, over: false),
      (spent: 80, limit: 100, warning: true, over: false),
      (spent: 99, limit: 100, warning: true, over: false),
      (spent: 100, limit: 100, warning: false, over: true),
      (spent: 101, limit: 100, warning: false, over: true),
      (spent: 266, limit: 333, warning: false, over: false), // 26600 < 26640
      (spent: 267, limit: 333, warning: true, over: false), // 26700 >= 26640
      (spent: 1, limit: 1, warning: false, over: true),
    ];

    for (final c in cases) {
      test('spent=${c.spent} / limit=${c.limit} -> warning=${c.warning}, over=${c.over}', () {
        final CategorySpendStatus status = CategorySpendStatus(
          category: cat,
          spentCents: c.spent,
          limitCents: c.limit,
          transactionCount: 1,
        );
        expect(status.isWarning, c.warning);
        expect(status.isAtOrOverLimit, c.over);
      });
    }

    test('negative limitCents is treated as unlimited', () {
      const CategorySpendStatus negativeLimit = CategorySpendStatus(
        category: cat,
        spentCents: 5000,
        limitCents: -100,
        transactionCount: 1,
      );
      expect(negativeLimit.hasLimit, isFalse);
      expect(negativeLimit.isWarning, isFalse);
      expect(negativeLimit.isAtOrOverLimit, isFalse);
      expect(negativeLimit.usageRatio, isNull);
    });

    test('MonthSummary separates warningAlerts and criticalAlerts accurately', () {
      const MonthSummary summary = MonthSummary(
        monthKey: '2026-11',
        baseIncomeCents: 10000,
        incomeEntriesCents: 0,
        totalSpentCents: 15000,
        totalBudgetLimitCents: 12000,
        categoryStatuses: <CategorySpendStatus>[],
        alerts: <BudgetAlert>[
          BudgetAlert(
            category: cat,
            spentCents: 8000,
            limitCents: 10000,
            severity: AlertSeverity.warning80,
          ),
          BudgetAlert(
            category: cat,
            spentCents: 12000,
            limitCents: 10000,
            severity: AlertSeverity.overBudget100,
          ),
        ],
        recentTransactions: <BudgetTransaction>[],
      );

      expect(summary.warningAlerts.length, 1);
      expect(summary.criticalAlerts.length, 1);
      expect(summary.moneyLeftCents, -5000);
      expect(summary.savingsRate, -0.5);
    });
  });
}
