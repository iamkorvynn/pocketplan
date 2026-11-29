import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../theme/app_colors.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';

/// Displays one month's income, spending, and saved totals in Monthly History.
class MonthlyHistoryTile extends StatelessWidget {
  const MonthlyHistoryTile({
    super.key,
    required this.entry,
    required this.currencySymbol,
    this.isSelected = false,
    this.onTap,
  });

  final MonthlyHistoryEntry entry;
  final String currencySymbol;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Brightness brightness = theme.brightness;
    final int saved = entry.savedCents;
    final Color savedColor = saved < 0
        ? AppColors.overBudgetColor(brightness)
        : AppColors.incomeColor(brightness);

    return Card(
      color: isSelected
          ? colors.primaryContainer.withValues(alpha: 0.35)
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      MonthDateUtils.formatMonthLabel(entry.monthKey),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Viewing',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _ColMetric(
                      label: 'Income',
                      value: MoneyUtils.formatCents(
                        entry.incomeCents,
                        symbol: currencySymbol,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _ColMetric(
                      label: 'Spent',
                      value: MoneyUtils.formatCents(
                        entry.spentCents,
                        symbol: currencySymbol,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _ColMetric(
                      label: 'Saved',
                      value: MoneyUtils.formatCents(
                        saved,
                        symbol: currencySymbol,
                      ),
                      valueColor: savedColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColMetric extends StatelessWidget {
  const _ColMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
