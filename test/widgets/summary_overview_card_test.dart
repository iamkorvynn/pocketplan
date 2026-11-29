import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/widgets/summary_overview_card.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('SummaryOverviewCard', () {
    testWidgets('displays income, spent, money left, and triggers setup button', (
      WidgetTester tester,
    ) async {
      bool setupTapped = false;
      const MonthSummary summary = MonthSummary(
        monthKey: '2026-11',
        baseIncomeCents: 400000,
        incomeEntriesCents: 100000,
        totalSpentCents: 200000,
        totalBudgetLimitCents: 250000,
        categoryStatuses: <CategorySpendStatus>[],
        alerts: <BudgetAlert>[],
        recentTransactions: <BudgetTransaction>[],
      );

      await tester.pumpWidget(
        wrapWithTestApp(
          Scaffold(
            body: SummaryOverviewCard(
              summary: summary,
              currencySymbol: r'$',
              onSetupBudget: () => setupTapped = true,
            ),
          ),
        ),
      );

      expect(find.text(r'$3,000.00'), findsOneWidget);
      expect(find.text(r'$5,000.00'), findsOneWidget);
      expect(find.text(r'$2,000.00'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
      expect(find.text(r'of $2,500.00 category budget'), findsOneWidget);

      await tester.tap(find.text('Edit monthly budget'));
      await tester.pump();
      expect(setupTapped, isTrue);
    });

    testWidgets('shows negative money left and empty prompt when unset', (
      WidgetTester tester,
    ) async {
      const MonthSummary overspent = MonthSummary(
        monthKey: '2026-11',
        baseIncomeCents: 0,
        incomeEntriesCents: 0,
        totalSpentCents: 15000,
        totalBudgetLimitCents: 0,
        categoryStatuses: <CategorySpendStatus>[],
        alerts: <BudgetAlert>[],
        recentTransactions: <BudgetTransaction>[],
      );

      await tester.pumpWidget(
        wrapWithTestApp(
          const Scaffold(
            body: SummaryOverviewCard(
              summary: overspent,
              currencySymbol: '₹',
            ),
          ),
        ),
      );

      expect(find.text('-₹150.00'), findsOneWidget);
      expect(find.text('No monthly budget set yet'), findsOneWidget);
    });
  });
}
