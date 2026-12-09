import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/money_utils.dart';

/// Circular progress ring visualizing monthly spending vs effective budget.
class MonthProgressRing extends StatelessWidget {
  const MonthProgressRing({
    super.key,
    required this.spentCents,
    required this.budgetCents,
    this.size = 112,
    this.strokeWidth = 11,
  });

  final int spentCents;
  final int budgetCents;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Brightness brightness = theme.brightness;

    final bool hasBudget = budgetCents > 0;
    final double ratio = hasBudget ? spentCents / budgetCents : 0.0;
    final double clampedRatio = ratio.clamp(0.0, 1.0);

    final Color activeColor;
    if (!hasBudget) {
      activeColor = colors.primary;
    } else if (spentCents >= budgetCents) {
      activeColor = AppColors.overBudgetColor(brightness);
    } else if (spentCents * 100 >= budgetCents * 80) {
      activeColor = AppColors.warningColor(brightness);
    } else {
      activeColor = colors.primary;
    }

    final String centerPercent =
        hasBudget ? MoneyUtils.formatPercentage(ratio) : '—';
    final String caption = hasBudget ? 'used' : 'no budget';

    return Semantics(
      excludeSemantics: true,
      label: hasBudget
          ? 'Monthly budget progress $centerPercent used'
          : 'No monthly budget set',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _ProgressRingPainter(
            progress: clampedRatio,
            trackColor: colors.surfaceContainerHighest,
            progressColor: activeColor,
            strokeWidth: strokeWidth,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  centerPercent,
                  style: AppColors.tabular(
                    theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: hasBudget && spentCents >= budgetCents
                          ? activeColor
                          : colors.onSurface,
                    ),
                  ),
                ),
                Text(
                  caption,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) {
      return;
    }

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) {
      return;
    }

    final Paint progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);
    const double startAngle = -math.pi / 2;
    final double sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(arcRect, startAngle, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(_ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
