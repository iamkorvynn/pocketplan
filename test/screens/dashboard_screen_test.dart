import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/dashboard_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('DashboardScreen', () {
    testWidgets('starts empty with no demo data and displays empty states', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(DashboardScreen(controller: c)),
      );
      await tester.pump();

      expect(find.text('PocketPlan'), findsOneWidget);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('₹0.00'), findsNWidgets(3));
      expect(find.text('No monthly budget set yet'), findsOneWidget);
      expect(find.text('No category spending or limits yet'), findsOneWidget);
    });

    testWidgets('displays unlimited category spending with no alert banner', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final BudgetCategory food = c.categories.firstWhere((e) => e.name == 'Food');

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 25000,
            categoryId: food.id,
            date: DateTime(2026, 11, 15),
            note: 'Market',
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(DashboardScreen(controller: c)),
      );
      await tester.pump();

      expect(find.text('₹250.00 • Unlimited'), findsOneWidget);
      expect(
        find.byKey(const Key('warning_spending_alert_banner')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('critical_spending_alert_banner')),
        findsNothing,
      );
    });

    testWidgets('shows 80% warning and 100% over-budget alert banners and navigates months', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;
      final int transportId =
          c.categories.firstWhere((e) => e.name == 'Transport').id!;

      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 200000,
          categoryLimits: <int, int?>{
            foodId: 10000,
            transportId: 10000,
          },
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 8500,
            categoryId: foodId,
            date: DateTime(2026, 11, 10),
            createdAtMs: 1,
          ),
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 12000,
            categoryId: transportId,
            date: DateTime(2026, 11, 11),
            createdAtMs: 2,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(DashboardScreen(controller: c)),
      );
      await tester.pump();

      expect(
        find.byKey(const Key('warning_spending_alert_banner')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('critical_spending_alert_banner')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('month_prev_button')));
      await pumpRealAsync(
        tester,
        until: () => c.selectedMonthKey == '2026-10',
      );
      expect(find.text('October 2026'), findsOneWidget);
      expect(find.text('No monthly budget set yet'), findsOneWidget);
    });

    testWidgets('opens Quick Add transaction form from dashboard FAB', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(DashboardScreen(controller: c)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('dashboard_quick_add_fab')));
      await tester.pump();
      await tester.pump();

      expect(find.text('Add Transaction'), findsOneWidget);
    });
  });
}
