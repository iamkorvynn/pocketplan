import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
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
    final Brightness brightness = theme.brightness;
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
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: theme.cardTheme.color ?? colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: <Widget>[
            IconButton(
              key: const Key('month_prev_button'),
              tooltip: 'Previous month',
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onTapMonth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        monthTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (monthStartDay > 1)
                        Text(
                          cycleSubtitle,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (onToday != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TextButton(
                  key: const Key('month_today_button'),
                  onPressed: onToday,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primaryPillBg(brightness),
                    foregroundColor: AppColors.primaryPillFg(brightness),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: const StadiumBorder(),
                  ),
                  child: const Text(
                    'Today',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            IconButton(
              key: const Key('month_next_button'),
              tooltip: 'Next month',
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
