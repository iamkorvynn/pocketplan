import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../models/budget_transaction.dart';
import '../models/category.dart';
import '../models/payment_method.dart';
import '../services/pocket_plan_controller.dart';
import '../theme/app_colors.dart';
import '../utils/budget_calculator.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';
import '../widgets/category_breakdown_bar.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/metric_stat_card.dart';
import '../widgets/month_switcher_bar.dart';
import '../widgets/monthly_history_tile.dart';
import '../widgets/six_month_trend_chart.dart';

/// Statistics, 6-month spending trends, top categories, and monthly history.
class StatsHistoryScreen extends StatelessWidget {
  const StatsHistoryScreen({
    super.key,
    required this.controller,
    this.onJumpToMonthDashboard,
  });

  final PocketPlanController controller;
  final VoidCallback? onJumpToMonthDashboard;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final StatsOverview stats = controller.statsOverview;
        final MonthSummary currentSummary = controller.monthSummary;
        final String currency = controller.settings.currencySymbol;
        final String monthLabel = MonthDateUtils.formatMonthLabel(
          controller.selectedMonthKey,
        );

        final BudgetTransaction? biggest = stats.biggestExpense;
        final BudgetCategory? biggestCategory = biggest == null
            ? null
            : controller.categoryById(biggest.categoryId);
        final String biggestValue = biggest == null
            ? 'None yet'
            : MoneyUtils.formatCents(biggest.amountCents, symbol: currency);
        final String? biggestSubtitle = biggest == null
            ? null
            : (biggest.note?.trim().isNotEmpty == true
                ? '${biggest.note} • ${biggestCategory?.name ?? 'Other'}'
                : '${biggestCategory?.name ?? 'Other'} • ${MonthDateUtils.formatShortDay(biggest.date)}');

        final String savingsRateText = stats.savingsRate == null
            ? '—'
            : MoneyUtils.formatPercentage(stats.savingsRate!);
        final Color? savingsAccent = stats.savingsRate == null
            ? null
            : (stats.savingsRate! < 0
                ? AppColors.overBudgetColor(brightness)
                : AppColors.incomeColor(brightness));

        MonthlyHistoryEntry? bestMonth;
        MonthlyHistoryEntry? worstMonth;
        if (stats.monthlyHistory.length >= 2) {
          bestMonth = stats.monthlyHistory.reduce(
            (MonthlyHistoryEntry a, MonthlyHistoryEntry b) =>
                a.spentCents <= b.spentCents ? a : b,
          );
          worstMonth = stats.monthlyHistory.reduce(
            (MonthlyHistoryEntry a, MonthlyHistoryEntry b) =>
                a.spentCents >= b.spentCents ? a : b,
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Stats & History',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: <Widget>[
              MonthSwitcherBar(
                monthKey: controller.selectedMonthKey,
                monthStartDay: controller.settings.monthStartDay,
                onPrevious: controller.goToPreviousMonth,
                onNext: controller.goToNextMonth,
                onToday: controller.isSelectedMonthCurrent
                    ? null
                    : controller.jumpToCurrentMonth,
              ),
              const SizedBox(height: 14),
              SixMonthTrendChart(
                points: stats.sixMonthTrend,
                selectedMonthKey: controller.selectedMonthKey,
                currencySymbol: currency,
                budgetLimitCents: currentSummary.effectiveBudgetCents > 0
                    ? currentSummary.effectiveBudgetCents
                    : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.today_outlined,
                      label: 'Avg daily spend',
                      value: MoneyUtils.formatCents(
                        stats.averageDailySpendCents,
                        symbol: currency,
                      ),
                      subtitle: monthLabel,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MetricStatCard(
                      icon: Icons.savings_outlined,
                      label: 'Savings rate',
                      value: savingsRateText,
                      subtitle: stats.savingsRate == null
                          ? 'No income logged'
                          : monthLabel,
                      accentColor: savingsAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              MetricStatCard(
                icon: Icons.trending_up_rounded,
                label: 'Biggest expense this month',
                value: biggestValue,
                subtitle: biggestSubtitle,
                accentColor: AppColors.expenseColor(brightness),
              ),
              if (bestMonth != null && worstMonth != null) ...<Widget>[
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _MonthExtremumCard(
                        title: 'BEST MONTH',
                        monthLabel: MonthDateUtils.formatShortMonthLabel(
                          bestMonth.monthKey,
                        ),
                        spentText: MoneyUtils.formatCents(
                          bestMonth.spentCents,
                          symbol: currency,
                        ),
                        icon: Icons.trending_down_rounded,
                        accent: AppColors.incomeColor(brightness),
                        tint: AppColors.primaryPillBg(brightness),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _MonthExtremumCard(
                        title: 'WORST MONTH',
                        monthLabel: MonthDateUtils.formatShortMonthLabel(
                          worstMonth.monthKey,
                        ),
                        spentText: MoneyUtils.formatCents(
                          worstMonth.spentCents,
                          symbol: currency,
                        ),
                        icon: Icons.trending_up_rounded,
                        accent: AppColors.expenseColor(brightness),
                        tint: AppColors.expenseContainerColor(brightness),
                      ),
                    ),
                  ],
                ),
              ],
              ..._buildPaymentMethodBreakdown(
                context: context,
                currency: currency,
              ),
              const SizedBox(height: 20),
              Text(
                'Top Categories Overall',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              if (stats.topCategoriesOverall.isEmpty)
                const EmptyStateCard(
                  icon: Icons.leaderboard_outlined,
                  title: 'No spending history yet',
                  subtitle:
                      'Your top spending categories across all months will appear here.',
                )
              else
                ...stats.topCategoriesOverall.take(5).map(
                  (CategorySpendStatus status) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: CategoryBreakdownBar(
                      status: status,
                      totalSpentCents: stats.totalOverallSpentCents,
                      currencySymbol: currency,
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Monthly History',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (stats.monthlyHistory.isNotEmpty)
                    Text(
                      'Tap a month to view',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (stats.monthlyHistory.isEmpty)
                const EmptyStateCard(
                  icon: Icons.calendar_month_outlined,
                  title: 'No monthly history yet',
                  subtitle:
                      'Income, spending, and savings per month will be summarized here.',
                )
              else
                ...stats.monthlyHistory.map(
                  (MonthlyHistoryEntry entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: MonthlyHistoryTile(
                      entry: entry,
                      currencySymbol: currency,
                      isSelected: entry.monthKey == controller.selectedMonthKey,
                      onTap: () async {
                        await controller.selectMonth(entry.monthKey);
                        onJumpToMonthDashboard?.call();
                      },
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildPaymentMethodBreakdown({
    required BuildContext context,
    required String currency,
  }) {
    final Map<PaymentMethod, int> totals =
        BudgetCalculator.paymentMethodTotals(controller.monthTransactions);
    if (totals.isEmpty) {
      return const <Widget>[];
    }
    final ThemeData theme = Theme.of(context);
    final List<MapEntry<PaymentMethod, int>> entries = totals.entries.toList()
      ..sort(
        (MapEntry<PaymentMethod, int> a, MapEntry<PaymentMethod, int> b) =>
            b.value.compareTo(a.value),
      );

    return <Widget>[
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Spending by Payment Method',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: entries
                    .map(
                      (MapEntry<PaymentMethod, int> e) => Chip(
                        avatar: Icon(e.key.icon, size: 16),
                        label: Text(
                          '${e.key.label}: ${MoneyUtils.formatCents(e.value, symbol: currency)}',
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            ],
          ),
        ),
      ),
    ];
  }
}

class _MonthExtremumCard extends StatelessWidget {
  const _MonthExtremumCard({
    required this.title,
    required this.monthLabel,
    required this.spentText,
    required this.icon,
    required this.accent,
    required this.tint,
  });

  final String title;
  final String monthLabel;
  final String spentText;
  final IconData icon;
  final Color accent;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: isDark ? 0.35 : 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                title,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
              Icon(icon, size: 16, color: accent),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            monthLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$spentText spent',
              style: AppColors.tabular(
                theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
