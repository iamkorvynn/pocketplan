import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../theme/app_colors.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';

/// Vertical bar chart showing monthly spending totals across the last 6 months.
class SixMonthTrendChart extends StatelessWidget {
  const SixMonthTrendChart({
    super.key,
    required this.points,
    required this.selectedMonthKey,
    required this.currencySymbol,
    this.budgetLimitCents,
  });

  final List<MonthlyTrendPoint> points;
  final String selectedMonthKey;
  final String currencySymbol;
  final int? budgetLimitCents;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    final int totalSpent = points.fold<int>(
      0,
      (int sum, MonthlyTrendPoint p) => sum + p.spentCents,
    );
    final int avgSpent = points.isEmpty ? 0 : (totalSpent / points.length).round();

    final int maxSpent = points.fold<int>(
      0,
      (int prev, MonthlyTrendPoint p) => math.max(prev, p.spentCents),
    );
    final bool hasLimit = budgetLimitCents != null && budgetLimitCents! > 0;
    final int chartMax = hasLimit
        ? math.max(maxSpent, budgetLimitCents!)
        : maxSpent;
    const double maxBarHeight = 104.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '6-Month Spending Trend',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (points.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Text(
                              '${MoneyUtils.formatCents(totalSpent, symbol: currencySymbol)} total',
                              style: AppColors.tabular(
                                theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              'avg ${MoneyUtils.formatCents(avgSpent, symbol: currencySymbol)}/mo',
                              style: AppColors.tabular(
                                theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (hasLimit)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPillBg(brightness),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Limit ${MoneyUtils.formatCompactCents(budgetLimitCents!, symbol: currencySymbol)}',
                      style: AppColors.tabular(
                        theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.primaryPillFg(brightness),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (points.isEmpty)
              const SizedBox(height: 120)
            else ...<Widget>[
              SizedBox(
                height: 168,
                child: Stack(
                  children: <Widget>[
                    if (hasLimit && chartMax > 0)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 24 +
                            ((budgetLimitCents! / chartMax) * maxBarHeight),
                        child: CustomPaint(
                          size: const Size(double.infinity, 2),
                          painter: _DashedLinePainter(
                            color: colors.primary.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: points.map((MonthlyTrendPoint point) {
                        final bool isSelected =
                            point.monthKey == selectedMonthKey;
                        final bool isOverLimit =
                            hasLimit && point.spentCents > budgetLimitCents!;
                        final double ratio = chartMax <= 0
                            ? 0.0
                            : point.spentCents / chartMax;
                        final double barHeight = point.spentCents <= 0
                            ? 4.0
                            : 10.0 + ratio * (maxBarHeight - 10.0);
                        final String valueLabel = point.spentCents <= 0
                            ? '0'
                            : MoneyUtils.formatCompactCents(
                                point.spentCents,
                                symbol: currencySymbol,
                              );
                        final String monthLabel =
                            MonthDateUtils.formatShortMonthLabel(point.monthKey);

                        final Color barColor;
                        if (point.spentCents <= 0) {
                          barColor = colors.surfaceContainerHighest;
                        } else if (isOverLimit) {
                          barColor = isSelected
                              ? AppColors.expenseColor(brightness)
                              : AppColors.expenseColor(brightness)
                                  .withValues(alpha: 0.72);
                        } else {
                          barColor = isSelected
                              ? colors.primary
                              : colors.primary.withValues(alpha: 0.48);
                        }

                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    valueLabel,
                                    style: AppColors.tabular(
                                      theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isOverLimit
                                            ? AppColors.expenseColor(brightness)
                                            : (isSelected
                                                ? colors.primary
                                                : colors.onSurfaceVariant),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  height: barHeight,
                                  width: 26,
                                  decoration: BoxDecoration(
                                    color: barColor,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                      bottom: Radius.circular(4),
                                    ),
                                    border: isSelected
                                        ? Border.all(
                                            color: isOverLimit
                                                ? AppColors.expenseColor(
                                                    brightness,
                                                  )
                                                : colors.primary,
                                            width: 1.5,
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    monthLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.normal,
                                      color: isSelected
                                          ? colors.primary
                                          : colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(growable: false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 6,
                  children: <Widget>[
                    _LegendItem(
                      color: colors.primary,
                      label: hasLimit ? 'Within budget' : 'Selected month',
                    ),
                    _LegendItem(
                      color: hasLimit
                          ? AppColors.expenseColor(brightness)
                          : colors.primary.withValues(alpha: 0.45),
                      label: hasLimit ? 'Over budget' : 'Prior months',
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    const double dashWidth = 5;
    const double dashSpace = 4;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + dashWidth, size.width), 0),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
