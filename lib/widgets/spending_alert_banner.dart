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
    final Color bgColor = isCritical
        ? AppColors.dangerContainerColor(brightness)
        : AppColors.warningContainerColor(brightness);
    final Color badgeTextColor =
        isCritical ? Colors.white : AppColors.warningPillFg(brightness);
    final Color borderColor = accent.withValues(alpha: isCritical ? 0.55 : 0.45);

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

    final String pillLabel =
        isCritical ? 'Over budget (100%+)' : 'Near limit (80%+)';

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$headline. $detail',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor.withValues(
            alpha: brightness == Brightness.dark ? 0.6 : 0.72,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: isCritical ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCritical
                    ? Icons.error_outline_rounded
                    : Icons.warning_amber_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: isCritical ? accent : bgColor,
                      borderRadius: BorderRadius.circular(999),
                      border: isCritical
                          ? null
                          : Border.all(color: accent.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      pillLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: badgeTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    headline,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isCritical ? accent : theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: AppColors.tabular(
                      theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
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
