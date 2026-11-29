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
        : AppColors.incomeColor(brightness);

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
        padding: const EdgeInsets.all(18),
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
                      Text(
                        'Money Left',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.onSurfaceVariant,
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
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: moneyLeftColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        budgetSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                MonthProgressRing(
                  spentCents: summary.totalSpentCents,
                  budgetCents: summary.effectiveBudgetCents,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Expanded(
                  child: _MetricPair(
                    label: 'Total Income',
                    value: MoneyUtils.formatCents(
                      summary.totalIncomeCents,
                      symbol: currencySymbol,
                    ),
                    valueColor: AppColors.incomeColor(brightness),
                    icon: Icons.south_west_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricPair(
                    label: 'Total Spent',
                    value: MoneyUtils.formatCents(
                      summary.totalSpentCents,
                      symbol: currencySymbol,
                    ),
                    valueColor: AppColors.expenseColor(brightness),
                    icon: Icons.north_east_rounded,
                  ),
                ),
              ],
            ),
            if (onSetupBudget != null) ...<Widget>[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onSetupBudget,
                  icon: const Icon(Icons.tune_rounded, size: 18),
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

class _MetricPair extends StatelessWidget {
  const _MetricPair({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.icon,
  });

  final String label;
  final String value;
  final Color valueColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: valueColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: valueColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
