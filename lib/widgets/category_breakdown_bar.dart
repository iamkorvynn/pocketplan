import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../theme/app_colors.dart';
import '../utils/money_utils.dart';
import 'category_icon_badge.dart';

/// Displays a category's spending amount and share of total spending with a bar.
class CategoryBreakdownBar extends StatelessWidget {
  const CategoryBreakdownBar({
    super.key,
    required this.status,
    required this.totalSpentCents,
    required this.currencySymbol,
    this.onTap,
  });

  final CategorySpendStatus status;
  final int totalSpentCents;
  final String currencySymbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final double share = status.shareOfTotal(totalSpentCents).clamp(0.0, 1.0);
    final String shareLabel = MoneyUtils.formatPercentage(share);
    final String amountLabel = MoneyUtils.formatCents(
      status.spentCents,
      symbol: currencySymbol,
    );
    final int count = status.transactionCount;
    final String countText = count == 1 ? '1 entry' : '$count entries';

    return Card(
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
                  CategoryIconBadge(
                    icon: status.category.icon,
                    color: status.category.color,
                    size: 40,
                    iconSize: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          status.category.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$countText • $shareLabel of total',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    amountLabel,
                    style: AppColors.tabular(
                      theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (onTap != null) ...<Widget>[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: share,
                  minHeight: 8,
                  backgroundColor: colors.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    status.category.color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
