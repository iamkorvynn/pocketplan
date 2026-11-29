import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_summary.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/widgets/category_budget_progress_tile.dart';
import 'package:pocketplan/widgets/monthly_history_tile.dart';
import 'package:pocketplan/widgets/six_month_trend_chart.dart';
import 'package:pocketplan/widgets/spending_alert_banner.dart';
import 'package:pocketplan/widgets/summary_overview_card.dart';
import 'package:pocketplan/widgets/transaction_tile.dart';

import '../helpers/test_app_harness.dart';

void main() {
  const BudgetCategory food = BudgetCategory(
    id: 1,
    name: 'Food',
    colorValue: 0xFF0D9488,
    iconCodePoint: 0xe532,
  );

  group('Dark mode widget rendering', () {
    testWidgets('SummaryOverviewCard and SpendingAlertBanner render cleanly in dark mode', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          themeMode: ThemeMode.dark,
          const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  SummaryOverviewCard(
                    currencySymbol: '₹',
                    summary: MonthSummary(
                      monthKey: '2026-11',
                      baseIncomeCents: 300000,
                      incomeEntriesCents: 0,
                      totalSpentCents: 180000,
                      totalBudgetLimitCents: 200000,
                      categoryStatuses: <CategorySpendStatus>[],
                      alerts: <BudgetAlert>[],
                      recentTransactions: <BudgetTransaction>[],
                    ),
                  ),
                  SpendingAlertBanner(
                    currencySymbol: '₹',
                    alerts: <BudgetAlert>[
                      BudgetAlert(
                        category: food,
                        spentCents: 8500,
                        limitCents: 10000,
                        severity: AlertSeverity.warning80,
                      ),
                      BudgetAlert(
                        category: food,
                        spentCents: 12000,
                        limitCents: 10000,
                        severity: AlertSeverity.overBudget100,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Money Left'), findsOneWidget);
      expect(find.text('Food passed 80% of budget'), findsOneWidget);
      expect(find.text('Food reached 100%+ of budget'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('CategoryBudgetProgressTile, TransactionTile, SixMonthTrendChart, MonthlyHistoryTile render in dark mode', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithTestApp(
          themeMode: ThemeMode.dark,
          Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: <Widget>[
                  const CategoryBudgetProgressTile(
                    currencySymbol: r'$',
                    status: CategorySpendStatus(
                      category: food,
                      spentCents: 11000,
                      limitCents: 10000,
                      transactionCount: 2,
                    ),
                  ),
                  TransactionTile(
                    currencySymbol: r'$',
                    category: food,
                    transaction: BudgetTransaction(
                      id: 1,
                      type: TransactionType.expense,
                      amountCents: 2500,
                      categoryId: 1,
                      date: DateTime(2026, 11, 29),
                      note: 'Dinner',
                      paymentMethod: PaymentMethod.card,
                      createdAtMs: 1,
                    ),
                  ),
                  const SixMonthTrendChart(
                    points: <MonthlyTrendPoint>[
                      MonthlyTrendPoint(
                        monthKey: '2026-11',
                        spentCents: 50000,
                        incomeCents: 100000,
                      ),
                    ],
                    selectedMonthKey: '2026-11',
                    currencySymbol: r'$',
                  ),
                  const MonthlyHistoryTile(
                    entry: MonthlyHistoryEntry(
                      monthKey: '2026-11',
                      incomeCents: 100000,
                      spentCents: 120000,
                    ),
                    currencySymbol: r'$',
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Over budget'), findsOneWidget);
      expect(find.text('Dinner'), findsOneWidget);
      expect(find.text('6-Month Spending Trend'), findsOneWidget);
      expect(find.text(r'-$200.00'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
