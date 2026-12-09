import 'package:material_ui/material_ui.dart';

import '../models/budget_transaction.dart';
import '../models/category.dart';
import '../theme/app_colors.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';
import 'category_icon_badge.dart';

/// Displays a single income or expense transaction row.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.currencySymbol,
    this.category,
    this.onTap,
    this.onDelete,
  });

  final BudgetTransaction transaction;
  final BudgetCategory? category;
  final String currencySymbol;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    final bool isIncome = transaction.isIncome;
    final Color badgeColor = isIncome
        ? AppColors.incomeColor(brightness)
        : (category?.color ?? AppColors.expenseColor(brightness));
    final IconData badgeIcon = isIncome
        ? Icons.payments_outlined
        : (category?.icon ?? Icons.category_outlined);

    final String categoryLabel = isIncome
        ? 'Income'
        : (category?.name ?? 'Other');
    final bool hasNote =
        transaction.note != null && transaction.note!.trim().isNotEmpty;
    final String primaryTitle = hasNote
        ? transaction.note!.trim()
        : categoryLabel;

    final List<String> metaParts = <String>[
      if (hasNote) categoryLabel,
      MonthDateUtils.formatDisplayDate(transaction.date),
      if (transaction.paymentMethod != null) transaction.paymentMethod!.label,
    ];

    final String amountText = isIncome
        ? '+${MoneyUtils.formatCents(transaction.amountCents, symbol: currencySymbol)}'
        : '-${MoneyUtils.formatCents(transaction.amountCents, symbol: currencySymbol)}';

    final Color amountColor = isIncome
        ? AppColors.incomeColor(brightness)
        : AppColors.expenseColor(brightness);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              CategoryIconBadge(
                icon: badgeIcon,
                color: badgeColor,
                size: 42,
                iconSize: 20,
                isCircle: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      primaryTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      metaParts.join(' • '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                amountText,
                style: AppColors.tabular(
                  theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: amountColor,
                  ),
                ),
              ),
              if (onDelete != null) ...<Widget>[
                const SizedBox(width: 2),
                IconButton(
                  tooltip: 'Delete transaction',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
