import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/widgets/spending_alert_banner.dart';

import '../helpers/test_app_harness.dart';

void main() {
  const BudgetCategory food = BudgetCategory(
    id: 1,
    name: 'Food',
    colorValue: 0xFF0D9488,
    iconCodePoint: 0xe532,
  );
  const BudgetCategory transport = BudgetCategory(
    id: 2,
    name: 'Transport',
    colorValue: 0xFF2563EB,
    iconCodePoint: 0xe1d7,
  );

  group('SpendingAlertBanner', () {
    testWidgets('renders nothing when alerts list is empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SpendingAlertBanner(
              alerts: <BudgetAlert>[],
              currencySymbol: r'$',
            ),
          ),
        ),
      );

      expect(
        find.byKey(const Key('warning_spending_alert_banner')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('critical_spending_alert_banner')),
        findsNothing,
      );
    });

    testWidgets('renders 80% warning and stronger 100% critical banner', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SpendingAlertBanner(
              currencySymbol: r'$',
              alerts: <BudgetAlert>[
                BudgetAlert(
                  category: transport,
                  spentCents: 12000,
                  limitCents: 10000,
                  severity: AlertSeverity.overBudget100,
                ),
                BudgetAlert(
                  category: food,
                  spentCents: 8500,
                  limitCents: 10000,
                  severity: AlertSeverity.warning80,
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.byKey(const Key('critical_spending_alert_banner')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('warning_spending_alert_banner')),
        findsOneWidget,
      );
      expect(
        find.text('Transport reached 100%+ of budget'),
        findsOneWidget,
      );
      expect(find.text('Food passed 80% of budget'), findsOneWidget);
    });
  });
}
