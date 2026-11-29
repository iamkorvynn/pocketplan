import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../theme/app_colors.dart';
import '../utils/money_utils.dart';
import 'category_icon_badge.dart';

/// Displays a category's monthly spending against its budget limit or Unlimited.
class CategoryBudgetProgressTile extends StatelessWidget {
  const CategoryBudgetProgressTile({
    super.key,
    required this.status,
    required this.currencySymbol,
    this.onTap,
  });

  final CategorySpendStatus status;
  final String currencySymbol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    final String spentText = MoneyUtils.formatCents(
      status.spentCents,
      symbol: currencySymbol,
    );

    final Color barColor;
    if (!status.hasLimit) {
      barColor = status.category.color;
    } else if (status.isAtOrOverLimit) {
      barColor = AppColors.overBudgetColor(brightness);
    } else if (status.isWarning) {
      barColor = AppColors.warningColor(brightness);
    } else {
      barColor = status.category.color;
    }

    final String trailingSummary;
    if (status.hasLimit) {
      final String limitText = MoneyUtils.formatCents(
        status.limitCents!,
        symbol: currencySymbol,
      );
      trailingSummary = '$spentText / $limitText';
    } else {
      trailingSummary = '$spentText • Unlimited';
    }

    return Card(
      color: status.isOverBudget
          ? AppColors.overBudgetColor(brightness).withValues(alpha: 0.06)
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
                  CategoryIconBadge(
                    icon: status.category.icon,
                    color: status.category.color,
                    size: 36,
                    iconSize: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                status.category.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (status.isOverBudget)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.overBudgetColor(
                                    brightness,
                                  ).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  'Over budget',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.overBudgetColor(
                                      brightness,
                                    ),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            else if (status.isWarning)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.warningColor(
                                    brightness,
                                  ).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  MoneyUtils.formatPercentage(
                                    status.usageRatio!,
                                  ),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.warningColor(brightness),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          trailingSummary,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: status.isAtOrOverLimit
                                ? AppColors.overBudgetColor(brightness)
                                : colors.onSurfaceVariant,
                            fontWeight: status.isAtOrOverLimit
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (status.hasLimit) ...<Widget>[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: status.usageRatio!.clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(barColor),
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
