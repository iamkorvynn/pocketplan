import 'package:material_ui/material_ui.dart';

import '../utils/date_utils.dart';

/// Header bar for navigating between months via tap arrows or horizontal swipe.
class MonthSwitcherBar extends StatelessWidget {
  const MonthSwitcherBar({
    super.key,
    required this.monthKey,
    required this.monthStartDay,
    required this.onPrevious,
    required this.onNext,
    this.onTapMonth,
    this.onToday,
  });

  final String monthKey;
  final int monthStartDay;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback? onTapMonth;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String monthTitle = MonthDateUtils.formatMonthLabel(monthKey);
    final String cycleSubtitle = MonthDateUtils.formatCycleRange(
      monthKey,
      monthStartDay: monthStartDay,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (DragEndDetails details) {
        final double velocity = details.primaryVelocity ?? 0;
        if (velocity > 200) {
          onPrevious();
        } else if (velocity < -200) {
          onNext();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          children: <Widget>[
            IconButton(
              key: const Key('month_prev_button'),
              tooltip: 'Previous month',
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: onTapMonth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        monthTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (monthStartDay > 1)
                        Text(
                          cycleSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              key: const Key('month_next_button'),
              tooltip: 'Next month',
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right),
            ),
            if (onToday != null)
              TextButton(
                key: const Key('month_today_button'),
                onPressed: onToday,
                child: const Text('Today'),
              ),
          ],
        ),
      ),
    );
  }
}
