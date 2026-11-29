import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../theme/app_colors.dart';
import '../utils/money_utils.dart';

/// Displays 80% warning and 100%+ over-budget alert banners for limited categories.
class SpendingAlertBanner extends StatelessWidget {
  const SpendingAlertBanner({
    super.key,
    required this.alerts,
    required this.currencySymbol,
  });

  final List<BudgetAlert> alerts;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<BudgetAlert> critical = alerts
        .where((BudgetAlert a) => a.severity == AlertSeverity.overBudget100)
        .toList(growable: false);
    final List<BudgetAlert> warnings = alerts
        .where((BudgetAlert a) => a.severity == AlertSeverity.warning80)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (critical.isNotEmpty)
          _AlertCard(
            key: const Key('critical_spending_alert_banner'),
            alerts: critical,
            currencySymbol: currencySymbol,
            isCritical: true,
          ),
        if (critical.isNotEmpty && warnings.isNotEmpty)
          const SizedBox(height: 8),
        if (warnings.isNotEmpty)
          _AlertCard(
            key: const Key('warning_spending_alert_banner'),
            alerts: warnings,
            currencySymbol: currencySymbol,
            isCritical: false,
          ),
      ],
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    super.key,
    required this.alerts,
    required this.currencySymbol,
    required this.isCritical,
  });

  final List<BudgetAlert> alerts;
  final String currencySymbol;
  final bool isCritical;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Brightness brightness = theme.brightness;
    final Color accent = isCritical
        ? AppColors.overBudgetColor(brightness)
        : AppColors.warningColor(brightness);
    final Color bgColor = accent.withValues(
      alpha: brightness == Brightness.dark
          ? (isCritical ? 0.22 : 0.16)
          : (isCritical ? 0.12 : 0.10),
    );
    final Color borderColor = accent.withValues(alpha: isCritical ? 0.7 : 0.5);

    final String headline = isCritical
        ? (alerts.length == 1
            ? '${alerts.first.category.name} reached 100%+ of budget'
            : '${alerts.length} categories reached 100%+ of budget')
        : (alerts.length == 1
            ? '${alerts.first.category.name} passed 80% of budget'
            : '${alerts.length} categories passed 80% of budget');

    final String detail = alerts
        .map(
          (BudgetAlert a) =>
              '${a.category.name}: ${MoneyUtils.formatCents(a.spentCents, symbol: currencySymbol)} / ${MoneyUtils.formatCents(a.limitCents, symbol: currencySymbol)} (${MoneyUtils.formatPercentage(a.usageRatio)})',
        )
        .join(' • ');

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$headline. $detail',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: isCritical ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              isCritical ? Icons.error_outline : Icons.warning_amber_rounded,
              color: accent,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    headline,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
