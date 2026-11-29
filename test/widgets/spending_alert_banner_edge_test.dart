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
  const BudgetCategory rent = BudgetCategory(
    id: 2,
    name: 'Rent',
    colorValue: 0xFF4F46E5,
    iconCodePoint: 0xe318,
  );

  group('SpendingAlertBanner edge cases', () {
    testWidgets('uses plural headline when multiple categories reach 80%', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SpendingAlertBanner(
              currencySymbol: '₹',
              alerts: <BudgetAlert>[
                BudgetAlert(
                  category: food,
                  spentCents: 8000,
                  limitCents: 10000,
                  severity: AlertSeverity.warning80,
                ),
                BudgetAlert(
                  category: rent,
                  spentCents: 9000,
                  limitCents: 10000,
                  severity: AlertSeverity.warning80,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('2 categories passed 80% of budget'), findsOneWidget);
      expect(
        find.byKey(const Key('critical_spending_alert_banner')),
        findsNothing,
      );
    });

    testWidgets('uses plural headline when multiple categories reach 100%+', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SpendingAlertBanner(
              currencySymbol: '€',
              alerts: <BudgetAlert>[
                BudgetAlert(
                  category: food,
                  spentCents: 10000,
                  limitCents: 10000,
                  severity: AlertSeverity.overBudget100,
                ),
                BudgetAlert(
                  category: rent,
                  spentCents: 15000,
                  limitCents: 10000,
                  severity: AlertSeverity.overBudget100,
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.text('2 categories reached 100%+ of budget'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('warning_spending_alert_banner')),
        findsNothing,
      );
    });
  });
}
