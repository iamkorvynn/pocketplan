import '../models/budget_summary.dart';
import '../models/budget_transaction.dart';
import '../models/category.dart';
import '../models/category_budget.dart';
import '../models/month_income.dart';
import '../models/payment_method.dart';
import '../models/transaction_type.dart';
import 'date_utils.dart';

/// Pure calculation functions for monthly summaries, alerts, and multi-month stats.
abstract final class BudgetCalculator {
  /// Builds the [MonthSummary] for [monthKey] from its cycle [transactions],
  /// [categories], [budgets], and optional [baseIncome].
  static MonthSummary buildMonthSummary({
    required String monthKey,
    required List<BudgetCategory> categories,
    required List<BudgetTransaction> transactions,
    required List<CategoryBudget> budgets,
    MonthIncome? baseIncome,
    int recentLimit = 5,
  }) {
    final int baseIncomeCents = baseIncome?.baseIncomeCents ?? 0;
    int incomeEntriesCents = 0;
    int totalSpentCents = 0;

    final Map<int, int> spentByCategory = <int, int>{};
    final Map<int, int> countByCategory = <int, int>{};
    final int? fallbackId = _findFallbackCategoryId(categories);

    for (final BudgetTransaction tx in transactions) {
      if (tx.type == TransactionType.income) {
        incomeEntriesCents += tx.amountCents;
      } else {
        totalSpentCents += tx.amountCents;
        final int? resolvedId = _resolveCategoryId(
          tx.categoryId,
          categories,
          fallbackId,
        );
        if (resolvedId != null) {
          spentByCategory[resolvedId] =
              (spentByCategory[resolvedId] ?? 0) + tx.amountCents;
          countByCategory[resolvedId] = (countByCategory[resolvedId] ?? 0) + 1;
        }
      }
    }

    final Map<int, int> limitByCategory = <int, int>{};
    int totalBudgetLimitCents = 0;
    for (final CategoryBudget budget in budgets) {
      if (budget.monthKey == monthKey && budget.limitCents > 0) {
        limitByCategory[budget.categoryId] = budget.limitCents;
        totalBudgetLimitCents += budget.limitCents;
      }
    }

    final List<CategorySpendStatus> statuses = <CategorySpendStatus>[];
    final List<BudgetAlert> alerts = <BudgetAlert>[];

    for (final BudgetCategory category in categories) {
      final int? id = category.id;
      if (id == null) {
        continue;
      }
      final int spent = spentByCategory[id] ?? 0;
      final int? limit = limitByCategory[id];
      final int txCount = countByCategory[id] ?? 0;

      final CategorySpendStatus status = CategorySpendStatus(
        category: category,
        spentCents: spent,
        limitCents: limit,
        transactionCount: txCount,
      );
      statuses.add(status);

      // Unlimited categories never trigger 80%/100% budget alerts.
      if (status.isAtOrOverLimit) {
        alerts.add(
          BudgetAlert(
            category: category,
            spentCents: spent,
            limitCents: limit!,
            severity: AlertSeverity.overBudget100,
          ),
        );
      } else if (status.isWarning) {
        alerts.add(
          BudgetAlert(
            category: category,
            spentCents: spent,
            limitCents: limit!,
            severity: AlertSeverity.warning80,
          ),
        );
      }
    }

    statuses.sort((CategorySpendStatus a, CategorySpendStatus b) {
      final int bySpend = b.spentCents.compareTo(a.spentCents);
      if (bySpend != 0) {
        return bySpend;
      }
      final int byLimit = (b.limitCents ?? 0).compareTo(a.limitCents ?? 0);
      if (byLimit != 0) {
        return byLimit;
      }
      return a.category.sortOrder.compareTo(b.category.sortOrder);
    });

    alerts.sort((BudgetAlert a, BudgetAlert b) {
      if (a.severity != b.severity) {
        return a.severity == AlertSeverity.overBudget100 ? -1 : 1;
      }
      return b.usageRatio.compareTo(a.usageRatio);
    });

    final List<BudgetTransaction> sortedTx = List<BudgetTransaction>.from(
      transactions,
    )..sort(_compareTransactionsNewestFirst);

    return MonthSummary(
      monthKey: monthKey,
      baseIncomeCents: baseIncomeCents,
      incomeEntriesCents: incomeEntriesCents,
      totalSpentCents: totalSpentCents,
      totalBudgetLimitCents: totalBudgetLimitCents,
      categoryStatuses: statuses,
      alerts: alerts,
      recentTransactions: sortedTx.take(recentLimit).toList(growable: false),
    );
  }

  /// Computes 6-month trends, overall top categories, monthly metrics, and
  /// multi-month history across all stored records.
  static StatsOverview buildStatsOverview({
    required String selectedMonthKey,
    required List<BudgetCategory> categories,
    required List<BudgetTransaction> allTransactions,
    required List<MonthIncome> allMonthIncomes,
    required List<CategoryBudget> allBudgets,
    int monthStartDay = 1,
    DateTime? now,
  }) {
    final Map<String, int> baseIncomeByMonth = <String, int>{
      for (final MonthIncome m in allMonthIncomes)
        if (m.baseIncomeCents > 0) m.monthKey: m.baseIncomeCents,
    };

    final Map<String, int> incomeEntriesByMonth = <String, int>{};
    final Map<String, int> spentByMonth = <String, int>{};
    final Map<int, int> overallSpentByCategory = <int, int>{};
    final Map<int, int> overallCountByCategory = <int, int>{};
    final Set<String> activeMonths = <String>{
      ...baseIncomeByMonth.keys,
      for (final CategoryBudget b in allBudgets)
        if (b.limitCents > 0) b.monthKey,
    };

    final int? fallbackId = _findFallbackCategoryId(categories);
    int totalOverallSpentCents = 0;
    BudgetTransaction? biggestExpenseInSelectedMonth;

    for (final BudgetTransaction tx in allTransactions) {
      final String bucketKey = MonthDateUtils.monthKeyForDate(
        tx.date,
        monthStartDay: monthStartDay,
      );
      activeMonths.add(bucketKey);

      if (tx.type == TransactionType.income) {
        incomeEntriesByMonth[bucketKey] =
            (incomeEntriesByMonth[bucketKey] ?? 0) + tx.amountCents;
      } else {
        spentByMonth[bucketKey] =
            (spentByMonth[bucketKey] ?? 0) + tx.amountCents;
        totalOverallSpentCents += tx.amountCents;

        final int? resolvedId = _resolveCategoryId(
          tx.categoryId,
          categories,
          fallbackId,
        );
        if (resolvedId != null) {
          overallSpentByCategory[resolvedId] =
              (overallSpentByCategory[resolvedId] ?? 0) + tx.amountCents;
          overallCountByCategory[resolvedId] =
              (overallCountByCategory[resolvedId] ?? 0) + 1;
        }

        if (bucketKey == selectedMonthKey) {
          if (biggestExpenseInSelectedMonth == null ||
              tx.amountCents > biggestExpenseInSelectedMonth.amountCents) {
            biggestExpenseInSelectedMonth = tx;
          }
        }
      }
    }

    final List<String> sixKeys =
        MonthDateUtils.lastNMonthKeys(selectedMonthKey, 6);
    final List<MonthlyTrendPoint> sixMonthTrend = sixKeys
        .map(
          (String key) => MonthlyTrendPoint(
            monthKey: key,
            spentCents: spentByMonth[key] ?? 0,
            incomeCents:
                (baseIncomeByMonth[key] ?? 0) +
                (incomeEntriesByMonth[key] ?? 0),
          ),
        )
        .toList(growable: false);

    final List<CategorySpendStatus> topCategories = <CategorySpendStatus>[];
    for (final BudgetCategory category in categories) {
      final int? id = category.id;
      if (id == null) {
        continue;
      }
      final int spent = overallSpentByCategory[id] ?? 0;
      if (spent <= 0) {
        continue;
      }
      topCategories.add(
        CategorySpendStatus(
          category: category,
          spentCents: spent,
          limitCents: null,
          transactionCount: overallCountByCategory[id] ?? 0,
        ),
      );
    }
    topCategories.sort((CategorySpendStatus a, CategorySpendStatus b) {
      final int bySpend = b.spentCents.compareTo(a.spentCents);
      if (bySpend != 0) {
        return bySpend;
      }
      return a.category.sortOrder.compareTo(b.category.sortOrder);
    });

    final int selectedIncome =
        (baseIncomeByMonth[selectedMonthKey] ?? 0) +
        (incomeEntriesByMonth[selectedMonthKey] ?? 0);
    final int selectedSpent = spentByMonth[selectedMonthKey] ?? 0;
    final double? savingsRate = selectedIncome <= 0
        ? null
        : (selectedIncome - selectedSpent) / selectedIncome;

    final int elapsedDays = MonthDateUtils.elapsedDaysInCycle(
      selectedMonthKey,
      monthStartDay: monthStartDay,
      now: now,
    );
    final int averageDailySpendCents =
        elapsedDays <= 0 ? 0 : selectedSpent ~/ elapsedDays;

    final List<String> sortedMonths = activeMonths.toList()
      ..sort((String a, String b) => b.compareTo(a));
    final List<MonthlyHistoryEntry> monthlyHistory = sortedMonths
        .map(
          (String key) => MonthlyHistoryEntry(
            monthKey: key,
            incomeCents:
                (baseIncomeByMonth[key] ?? 0) +
                (incomeEntriesByMonth[key] ?? 0),
            spentCents: spentByMonth[key] ?? 0,
          ),
        )
        .toList(growable: false);

    return StatsOverview(
      sixMonthTrend: sixMonthTrend,
      topCategoriesOverall: topCategories,
      averageDailySpendCents: averageDailySpendCents,
      savingsRate: savingsRate,
      biggestExpense: biggestExpenseInSelectedMonth,
      monthlyHistory: monthlyHistory,
      totalOverallSpentCents: totalOverallSpentCents,
    );
  }

  /// Computes total expense cents grouped by [PaymentMethod] for a transaction list.
  static Map<PaymentMethod, int> paymentMethodTotals(
    List<BudgetTransaction> transactions,
  ) {
    final Map<PaymentMethod, int> totals = <PaymentMethod, int>{};
    for (final BudgetTransaction tx in transactions) {
      if (tx.type == TransactionType.expense && tx.paymentMethod != null) {
        final PaymentMethod method = tx.paymentMethod!;
        totals[method] = (totals[method] ?? 0) + tx.amountCents;
      }
    }
    return totals;
  }

  static int? _findFallbackCategoryId(List<BudgetCategory> categories) {
    for (final BudgetCategory category in categories) {
      if (category.isFallback && category.id != null) {
        return category.id;
      }
    }
    return null;
  }

  static int? _resolveCategoryId(
    int? categoryId,
    List<BudgetCategory> categories,
    int? fallbackId,
  ) {
    if (categoryId != null) {
      for (final BudgetCategory category in categories) {
        if (category.id == categoryId) {
          return categoryId;
        }
      }
    }
    return fallbackId;
  }

  static int _compareTransactionsNewestFirst(
    BudgetTransaction a,
    BudgetTransaction b,
  ) {
    final int byDate = b.date.compareTo(a.date);
    if (byDate != 0) {
      return byDate;
    }
    final int byCreated = b.createdAtMs.compareTo(a.createdAtMs);
    if (byCreated != 0) {
      return byCreated;
    }
    return (b.id ?? 0).compareTo(a.id ?? 0);
  }
}
