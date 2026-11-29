import 'budget_transaction.dart';
import 'category.dart';

/// Severity level for category spending alerts.
enum AlertSeverity {
  /// Category reached 80%–99% of its monthly budget limit.
  warning80,

  /// Category reached or exceeded 100% of its monthly budget limit.
  overBudget100,
}

/// Monthly spending and budget limit status for a single category.
class CategorySpendStatus {
  const CategorySpendStatus({
    required this.category,
    required this.spentCents,
    required this.limitCents,
    required this.transactionCount,
  });

  /// Target spending category.
  final BudgetCategory category;

  /// Total spent in this category during the period (cents).
  final int spentCents;

  /// Monthly budget limit in cents (`null` or `<= 0` means unlimited).
  final int? limitCents;

  /// Number of expense transactions in this category during the period.
  final int transactionCount;

  /// Whether a finite positive budget limit is configured.
  bool get hasLimit => limitCents != null && limitCents! > 0;

  /// Spending ratio against [limitCents], or `null` when unlimited.
  double? get usageRatio => hasLimit ? spentCents / limitCents! : null;

  /// True when spending is at least 80% of the limit and below 100%.
  bool get isWarning =>
      hasLimit &&
      spentCents * 100 >= limitCents! * 80 &&
      spentCents < limitCents!;

  /// True when spending has reached or exceeded 100% of the limit.
  bool get isAtOrOverLimit => hasLimit && spentCents >= limitCents!;

  /// True when spending strictly exceeds 100% of the limit.
  bool get isOverBudget => hasLimit && spentCents > limitCents!;

  /// Remaining allowance in cents (negative when over budget; `null` if unlimited).
  int? get remainingCents => hasLimit ? limitCents! - spentCents : null;

  /// Share (`0.0..1.0`) of [totalSpentCents] represented by this category.
  double shareOfTotal(int totalSpentCents) =>
      totalSpentCents <= 0 ? 0.0 : spentCents / totalSpentCents;
}

/// Active alert raised when a limited category passes 80% or 100%.
class BudgetAlert {
  const BudgetAlert({
    required this.category,
    required this.spentCents,
    required this.limitCents,
    required this.severity,
  });

  /// Category triggering the alert.
  final BudgetCategory category;

  /// Amount spent in cents.
  final int spentCents;

  /// Configured limit in cents.
  final int limitCents;

  /// Threshold severity.
  final AlertSeverity severity;

  /// Spending ratio against [limitCents].
  double get usageRatio => limitCents <= 0 ? 0.0 : spentCents / limitCents;
}

/// Aggregated financial snapshot for a single month cycle.
class MonthSummary {
  const MonthSummary({
    required this.monthKey,
    required this.baseIncomeCents,
    required this.incomeEntriesCents,
    required this.totalSpentCents,
    required this.totalBudgetLimitCents,
    required this.categoryStatuses,
    required this.alerts,
    required this.recentTransactions,
  });

  /// Selected `yyyy-MM` month key.
  final String monthKey;

  /// Configured base monthly income (salary/allowance) in cents.
  final int baseIncomeCents;

  /// Sum of income transactions recorded in this month in cents.
  final int incomeEntriesCents;

  /// Total spent across all expense transactions in this month in cents.
  final int totalSpentCents;

  /// Sum of all finite category budget limits for this month in cents.
  final int totalBudgetLimitCents;

  /// Per-category spend and limit statuses.
  final List<CategorySpendStatus> categoryStatuses;

  /// Active 80% and 100% alerts sorted by severity then ratio.
  final List<BudgetAlert> alerts;

  /// Recent transactions sorted newest first.
  final List<BudgetTransaction> recentTransactions;

  /// Combined monthly income (base + income transactions) in cents.
  int get totalIncomeCents => baseIncomeCents + incomeEntriesCents;

  /// Money left (`totalIncomeCents - totalSpentCents`) in cents.
  int get moneyLeftCents => totalIncomeCents - totalSpentCents;

  /// Budget denominator used for the month progress ring.
  ///
  /// Uses [totalBudgetLimitCents] when category limits exist, otherwise falls
  /// back to [totalIncomeCents].
  int get effectiveBudgetCents =>
      totalBudgetLimitCents > 0 ? totalBudgetLimitCents : totalIncomeCents;

  /// Progress ratio (`totalSpentCents / effectiveBudgetCents`).
  double get budgetProgressRatio =>
      effectiveBudgetCents <= 0 ? 0.0 : totalSpentCents / effectiveBudgetCents;

  /// Savings rate (`(income - spent) / income`), or `null` when income is 0.
  double? get savingsRate => totalIncomeCents <= 0
      ? null
      : (totalIncomeCents - totalSpentCents) / totalIncomeCents;

  /// Warning alerts (80%..99%).
  List<BudgetAlert> get warningAlerts => alerts
      .where((BudgetAlert a) => a.severity == AlertSeverity.warning80)
      .toList(growable: false);

  /// Critical alerts (100%+).
  List<BudgetAlert> get criticalAlerts => alerts
      .where((BudgetAlert a) => a.severity == AlertSeverity.overBudget100)
      .toList(growable: false);
}

/// Single bar point in the 6-month spending trend chart.
class MonthlyTrendPoint {
  const MonthlyTrendPoint({
    required this.monthKey,
    required this.spentCents,
    required this.incomeCents,
  });

  final String monthKey;
  final int spentCents;
  final int incomeCents;
}

/// Monthly history row summarizing income, spending, and savings.
class MonthlyHistoryEntry {
  const MonthlyHistoryEntry({
    required this.monthKey,
    required this.incomeCents,
    required this.spentCents,
  });

  final String monthKey;
  final int incomeCents;
  final int spentCents;

  /// Saved amount (`incomeCents - spentCents`) in cents.
  int get savedCents => incomeCents - spentCents;
}

/// Aggregated statistics and multi-month history overview.
class StatsOverview {
  const StatsOverview({
    required this.sixMonthTrend,
    required this.topCategoriesOverall,
    required this.averageDailySpendCents,
    required this.savingsRate,
    required this.biggestExpense,
    required this.monthlyHistory,
    required this.totalOverallSpentCents,
  });

  final List<MonthlyTrendPoint> sixMonthTrend;
  final List<CategorySpendStatus> topCategoriesOverall;
  final int averageDailySpendCents;
  final double? savingsRate;
  final BudgetTransaction? biggestExpense;
  final List<MonthlyHistoryEntry> monthlyHistory;
  final int totalOverallSpentCents;
}
