import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/widgets/summary_overview_card.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('SummaryOverviewCard edge cases', () {
    testWidgets('uses income subtitle when category budgets are 0 but income exists', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SummaryOverviewCard(
              currencySymbol: r'$',
              summary: MonthSummary(
                monthKey: '2026-11',
                baseIncomeCents: 100000,
                incomeEntriesCents: 50000,
                totalSpentCents: 30000,
                totalBudgetLimitCents: 0,
                categoryStatuses: <CategorySpendStatus>[],
                alerts: <BudgetAlert>[],
                recentTransactions: <BudgetTransaction>[],
              ),
            ),
          ),
        ),
      );

      expect(find.text(r'$1,200.00'), findsOneWidget);
      expect(find.text(r'$1,500.00'), findsOneWidget);
      expect(find.text(r'$300.00'), findsOneWidget);
      expect(find.text(r'of $1,500.00 income'), findsOneWidget);
      expect(find.text('20%'), findsOneWidget);
      expect(find.text('Edit monthly budget'), findsNothing);
      expect(find.text('This Month'), findsOneWidget);
    });
  });
}
