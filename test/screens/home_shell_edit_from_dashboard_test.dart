import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/home_shell.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('HomeShell edit transaction from Dashboard', () {
    testWidgets('editing a recent transaction updates Dashboard totals and triggers alert banner', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.saveMonthSetup(
          baseIncomeCents: 200000,
          categoryLimits: <int, int?>{foodId: 10000},
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 3000,
            categoryId: foodId,
            date: DateTime(2026, 11, 20),
            note: 'Groceries',
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(wrapWithTestApp(HomeShell(controller: c)));
      await tester.pump();
      expect(find.byKey(const Key('warning_spending_alert_banner')), findsNothing);

      // Tap recent transaction 'Groceries' to open TransactionFormScreen in edit mode
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pump();
      await tester.tap(find.text('Groceries'));
      await tester.pump();
      await tester.pump();

      await tester.enterText(find.byKey(const Key('tx_amount_field')), '85');
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.monthSummary.totalSpentCents == 8500,
      );
      await tester.pump();

      expect(
        find.byKey(const Key('warning_spending_alert_banner')),
        findsOneWidget,
      );
    });
  });
}
