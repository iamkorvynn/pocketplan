import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/widgets/month_progress_ring.dart';
import 'package:pocketplan/widgets/month_switcher_bar.dart';
import 'package:pocketplan/widgets/spending_alert_banner.dart';

import '../helpers/test_app_harness.dart';

void main() {
  const BudgetCategory food = BudgetCategory(
    id: 1,
    name: 'Food',
    colorValue: 0xFF0D9488,
    iconCodePoint: 0xe532,
  );

  group('Accessibility semantics', () {
    testWidgets('MonthProgressRing exposes semantic budget usage label', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: MonthProgressRing(spentCents: 4000, budgetCents: 10000),
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('Monthly budget progress 40% used'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: MonthProgressRing(spentCents: 0, budgetCents: 0),
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('No monthly budget set'),
        findsOneWidget,
      );
    });

    testWidgets('SpendingAlertBanner exposes semantic alert label and MonthSwitcherBar exposes tooltips', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: Column(
              children: <Widget>[
                MonthSwitcherBar(
                  monthKey: '2026-11',
                  monthStartDay: 1,
                  onPrevious: () {},
                  onNext: () {},
                ),
                const SpendingAlertBanner(
                  currencySymbol: r'$',
                  alerts: <BudgetAlert>[
                    BudgetAlert(
                      category: food,
                      spentCents: 8000,
                      limitCents: 10000,
                      severity: AlertSeverity.warning80,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byTooltip('Previous month'), findsOneWidget);
      expect(find.byTooltip('Next month'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          r'Food passed 80% of budget. Food: $80.00 / $100.00 (80%)',
        ),
        findsOneWidget,
      );
    });
  });
}
