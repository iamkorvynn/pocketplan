import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/transactions_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('TransactionsScreen edge cases', () {
    testWidgets('searches by payment method and shows Clear filters when empty', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1800,
            categoryId: foodId,
            date: DateTime(2026, 11, 20),
            note: 'Bagel',
            paymentMethod: PaymentMethod.upi,
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(TransactionsScreen(controller: c)),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const Key('transactions_search_field')),
        'upi',
      );
      await tester.pump();
      expect(find.text('Bagel'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('transactions_search_field')),
        'nonexistent',
      );
      await tester.pump();
      expect(find.text('No matching entries'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pump();
      expect(find.text('Bagel'), findsOneWidget);
    });

    testWidgets('cancelling delete keeps transaction intact', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1000,
            categoryId: foodId,
            date: DateTime(2026, 11, 10),
            note: 'Tea',
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(TransactionsScreen(controller: c)),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Delete transaction'));
      await tester.pump();
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(c.monthTransactions.length, 1);
    });
  });
}
