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
    this.onEdit,
    this.editButtonKey,
  });

  final CategorySpendStatus status;
  final String currencySymbol;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final Key? editButtonKey;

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
      barColor = colors.primary;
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

    final String? statusPillLabel;
    final Color? statusPillBg;
    final Color? statusPillFg;
    if (!status.hasLimit) {
      statusPillLabel = null;
      statusPillBg = null;
      statusPillFg = null;
    } else if (status.isOverBudget) {
      statusPillLabel = 'Over budget';
      statusPillBg = AppColors.dangerContainerColor(brightness);
      statusPillFg = AppColors.overBudgetColor(brightness);
    } else if (status.isAtOrOverLimit) {
      statusPillLabel = 'Limit reached';
      statusPillBg = AppColors.dangerContainerColor(brightness);
      statusPillFg = AppColors.overBudgetColor(brightness);
    } else if (status.isWarning) {
      statusPillLabel = 'Near limit';
      statusPillBg = AppColors.warningContainerColor(brightness);
      statusPillFg = AppColors.warningPillFg(brightness);
    } else {
      statusPillLabel = 'On track';
      statusPillBg = AppColors.primaryPillBg(brightness);
      statusPillFg = AppColors.primaryPillFg(brightness);
    }

    final Color? cardTint = status.isOverBudget
        ? AppColors.overBudgetColor(brightness).withValues(alpha: 0.06)
        : (status.isWarning
            ? AppColors.warningColor(brightness).withValues(alpha: 0.05)
            : null);

    return Card(
      color: cardTint,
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
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          trailingSummary,
                          style: AppColors.tabular(
                            theme.textTheme.bodySmall?.copyWith(
                              color: status.isAtOrOverLimit
                                  ? AppColors.overBudgetColor(brightness)
                                  : colors.onSurfaceVariant,
                              fontWeight: status.isAtOrOverLimit
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onEdit != null)
                    IconButton(
                      key: editButtonKey,
                      tooltip: 'Edit ${status.category.name}',
                      onPressed: onEdit,
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: colors.onSurfaceVariant,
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
                    minHeight: 8.5,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(barColor),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    if (statusPillLabel != null &&
                        statusPillBg != null &&
                        statusPillFg != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: statusPillBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          statusPillLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: statusPillFg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    Text(
                      MoneyUtils.formatPercentage(status.usageRatio!),
                      style: AppColors.tabular(
                        theme.textTheme.labelSmall?.copyWith(
                          color: status.isAtOrOverLimit
                              ? AppColors.overBudgetColor(brightness)
                              : (status.isWarning
                                  ? AppColors.warningColor(brightness)
                                  : colors.primary),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
