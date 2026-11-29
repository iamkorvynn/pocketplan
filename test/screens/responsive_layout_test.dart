import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/categories_screen.dart';
import 'package:pocketplan/screens/dashboard_screen.dart';
import 'package:pocketplan/screens/home_shell.dart';
import 'package:pocketplan/screens/monthly_budget_setup_screen.dart';
import 'package:pocketplan/screens/settings_screen.dart';
import 'package:pocketplan/screens/stats_history_screen.dart';
import 'package:pocketplan/screens/transaction_form_screen.dart';
import 'package:pocketplan/screens/transactions_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('Compact 360x640 phone layout overflow tests', () {
    void setCompactViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    Future<PocketPlanController> sampleController(WidgetTester tester) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;
      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 99999999,
          categoryLimits: <int, int?>{foodId: 50000},
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 55000,
            categoryId: foodId,
            date: DateTime(2026, 11, 15),
            note: 'Large grocery shopping trip with family',
            paymentMethod: PaymentMethod.card,
            createdAtMs: 1,
          ),
        );
      });
      return c;
    }

    testWidgets('HomeShell and DashboardScreen render without overflow on 360x640', (
      WidgetTester tester,
    ) async {
      setCompactViewport(tester);
      final PocketPlanController c = await sampleController(tester);

      await tester.pumpWidget(wrapWithTestApp(HomeShell(controller: c)));
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(wrapWithTestApp(DashboardScreen(controller: c)));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('Transactions, Categories, Stats, Settings render without overflow on 360x640', (
      WidgetTester tester,
    ) async {
      setCompactViewport(tester);
      final PocketPlanController c = await sampleController(tester);

      for (final Widget screen in <Widget>[
        TransactionsScreen(controller: c),
        CategoriesScreen(controller: c),
        StatsHistoryScreen(controller: c),
        SettingsScreen(controller: c),
      ]) {
        await tester.pumpWidget(wrapWithTestApp(screen));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('TransactionFormScreen and MonthlyBudgetSetupScreen render without overflow on 360x640', (
      WidgetTester tester,
    ) async {
      setCompactViewport(tester);
      final PocketPlanController c = await sampleController(tester);

      await tester.pumpWidget(
        wrapWithTestApp(TransactionFormScreen(controller: c)),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        wrapWithTestApp(MonthlyBudgetSetupScreen(controller: c)),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
