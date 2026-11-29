import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../utils/date_utils.dart';
import '../utils/money_utils.dart';

/// Vertical bar chart showing monthly spending totals across the last 6 months.
class SixMonthTrendChart extends StatelessWidget {
  const SixMonthTrendChart({
    super.key,
    required this.points,
    required this.selectedMonthKey,
    required this.currencySymbol,
  });

  final List<MonthlyTrendPoint> points;
  final String selectedMonthKey;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final int maxSpent = points.fold<int>(
      0,
      (int prev, MonthlyTrendPoint p) => math.max(prev, p.spentCents),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '6-Month Spending Trend',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            if (points.isEmpty)
              const SizedBox(height: 120)
            else
              SizedBox(
                height: 160,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: points.map((MonthlyTrendPoint point) {
                    final bool isSelected = point.monthKey == selectedMonthKey;
                    final double ratio =
                        maxSpent <= 0 ? 0.0 : point.spentCents / maxSpent;
                    final double barHeight =
                        point.spentCents <= 0 ? 4.0 : 12.0 + ratio * 88.0;
                    final String valueLabel = point.spentCents <= 0
                        ? '0'
                        : MoneyUtils.formatCompactCents(
                            point.spentCents,
                            symbol: currencySymbol,
                          );
                    final String monthLabel =
                        MonthDateUtils.formatShortMonthLabel(point.monthKey);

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
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? colors.primary
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: barHeight,
                              width: 24,
                              decoration: BoxDecoration(
                                color: point.spentCents <= 0
                                    ? colors.surfaceContainerHighest
                                    : (isSelected
                                        ? colors.primary
                                        : colors.primary.withValues(
                                            alpha: 0.42,
                                          )),
                                borderRadius: BorderRadius.circular(8),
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
                                      ? colors.onSurface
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
              ),
          ],
        ),
      ),
    );
  }
}
