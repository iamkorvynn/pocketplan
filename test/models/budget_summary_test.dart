import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';

void main() {
  const BudgetCategory food = BudgetCategory(
    id: 1,
    name: 'Food',
    colorValue: 0xFF0D9488,
    iconCodePoint: 0xe532,
  );

  group('CategorySpendStatus', () {
    test('treats null or zero limit as unlimited with no warning or alert', () {
      const CategorySpendStatus noLimit = CategorySpendStatus(
        category: food,
        spentCents: 999999,
        limitCents: null,
        transactionCount: 5,
      );
      expect(noLimit.hasLimit, isFalse);
      expect(noLimit.usageRatio, isNull);
      expect(noLimit.isWarning, isFalse);
      expect(noLimit.isAtOrOverLimit, isFalse);
      expect(noLimit.isOverBudget, isFalse);
      expect(noLimit.remainingCents, isNull);

      const CategorySpendStatus zeroLimit = CategorySpendStatus(
        category: food,
        spentCents: 5000,
        limitCents: 0,
        transactionCount: 1,
      );
      expect(zeroLimit.hasLimit, isFalse);
    });

    test('triggers warning at 80% and over-limit at 100%+', () {
      const CategorySpendStatus below = CategorySpendStatus(
        category: food,
        spentCents: 7999,
        limitCents: 10000,
        transactionCount: 2,
      );
      expect(below.isWarning, isFalse);
      expect(below.isAtOrOverLimit, isFalse);

      const CategorySpendStatus at80 = CategorySpendStatus(
        category: food,
        spentCents: 8000,
        limitCents: 10000,
        transactionCount: 2,
      );
      expect(at80.isWarning, isTrue);
      expect(at80.isAtOrOverLimit, isFalse);
      expect(at80.remainingCents, 2000);

      const CategorySpendStatus at100 = CategorySpendStatus(
        category: food,
        spentCents: 10000,
        limitCents: 10000,
        transactionCount: 3,
      );
      expect(at100.isWarning, isFalse);
      expect(at100.isAtOrOverLimit, isTrue);
      expect(at100.isOverBudget, isFalse);

      const CategorySpendStatus over = CategorySpendStatus(
        category: food,
        spentCents: 12500,
        limitCents: 10000,
        transactionCount: 4,
      );
      expect(over.isAtOrOverLimit, isTrue);
      expect(over.isOverBudget, isTrue);
      expect(over.remainingCents, -2500);
    });

    test('computes shareOfTotal safely when total is zero', () {
      const CategorySpendStatus status = CategorySpendStatus(
        category: food,
        spentCents: 2500,
        limitCents: null,
        transactionCount: 1,
      );
      expect(status.shareOfTotal(0), 0.0);
      expect(status.shareOfTotal(10000), 0.25);
    });
  });

  group('MonthSummary and MonthlyHistoryEntry', () {
    test('computes totals, effective budget, and savings rate', () {
      const MonthSummary summary = MonthSummary(
        monthKey: '2026-11',
        baseIncomeCents: 400000,
        incomeEntriesCents: 50000,
        totalSpentCents: 150000,
        totalBudgetLimitCents: 300000,
        categoryStatuses: <CategorySpendStatus>[],
        alerts: <BudgetAlert>[],
        recentTransactions: <BudgetTransaction>[],
      );

      expect(summary.totalIncomeCents, 450000);
      expect(summary.moneyLeftCents, 300000);
      expect(summary.effectiveBudgetCents, 300000);
      expect(summary.budgetProgressRatio, 0.5);
      expect(summary.savingsRate, closeTo(2 / 3, 0.0001));
    });

    test('falls back to income when no category limits exist and handles zero income', () {
      const MonthSummary noLimits = MonthSummary(
        monthKey: '2026-11',
        baseIncomeCents: 0,
        incomeEntriesCents: 0,
        totalSpentCents: 5000,
        totalBudgetLimitCents: 0,
        categoryStatuses: <CategorySpendStatus>[],
        alerts: <BudgetAlert>[],
        recentTransactions: <BudgetTransaction>[],
      );
      expect(noLimits.effectiveBudgetCents, 0);
      expect(noLimits.budgetProgressRatio, 0.0);
      expect(noLimits.savingsRate, isNull);
      expect(noLimits.moneyLeftCents, -5000);

      const MonthlyHistoryEntry history = MonthlyHistoryEntry(
        monthKey: '2026-11',
        incomeCents: 100000,
        spentCents: 40000,
      );
      expect(history.savedCents, 60000);
    });
  });
}
