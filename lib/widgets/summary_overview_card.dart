import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../theme/app_colors.dart';
import '../utils/money_utils.dart';
import 'month_progress_ring.dart';

/// Dashboard hero card summarizing monthly income, spending, money left, and ring.
class SummaryOverviewCard extends StatelessWidget {
  const SummaryOverviewCard({
    super.key,
    required this.summary,
    required this.currencySymbol,
    this.onSetupBudget,
  });

  final MonthSummary summary;
  final String currencySymbol;
  final VoidCallback? onSetupBudget;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    final int moneyLeft = summary.moneyLeftCents;
    final Color moneyLeftColor = moneyLeft < 0
        ? AppColors.overBudgetColor(brightness)
        : colors.onSurface;

    final String budgetSubtitle;
    if (summary.totalBudgetLimitCents > 0) {
      budgetSubtitle =
          'of ${MoneyUtils.formatCents(summary.totalBudgetLimitCents, symbol: currencySymbol)} category budget';
    } else if (summary.totalIncomeCents > 0) {
      budgetSubtitle =
          'of ${MoneyUtils.formatCents(summary.totalIncomeCents, symbol: currencySymbol)} income';
    } else {
      budgetSubtitle = 'No monthly budget set yet';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryPillBg(brightness),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.calendar_month_rounded,
                                size: 14,
                                color: AppColors.primaryPillFg(brightness),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'This Month',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.primaryPillFg(brightness),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Money Left',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          MoneyUtils.formatCents(
                            moneyLeft,
                            symbol: currencySymbol,
                          ),
                          key: const Key('summary_money_left'),
                          style: AppColors.tabular(
                            theme.textTheme.headlineLarge?.copyWith(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              color: moneyLeftColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        budgetSubtitle,
                        style: AppColors.tabular(
                          theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                MonthProgressRing(
                  spentCents: summary.totalSpentCents,
                  budgetCents: summary.effectiveBudgetCents,
                  size: 108,
                  strokeWidth: 11,
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _MetricTile(
                    label: 'Total Income',
                    value: MoneyUtils.formatCents(
                      summary.totalIncomeCents,
                      symbol: currencySymbol,
                    ),
                    valueColor: AppColors.incomeColor(brightness),
                    iconBg: AppColors.incomeContainerColor(brightness),
                    icon: Icons.arrow_downward_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Total Spent',
                    value: MoneyUtils.formatCents(
                      summary.totalSpentCents,
                      symbol: currencySymbol,
                    ),
                    valueColor: AppColors.expenseColor(brightness),
                    iconBg: AppColors.expenseContainerColor(brightness),
                    icon: Icons.arrow_upward_rounded,
                  ),
                ),
              ],
            ),
            if (onSetupBudget != null) ...<Widget>[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonalIcon(
                  onPressed: onSetupBudget,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.tune_rounded, size: 17),
                  label: const Text('Edit monthly budget'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.iconBg,
    required this.icon,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Color iconBg;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: valueColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: AppColors.tabular(
                      theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: valueColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
