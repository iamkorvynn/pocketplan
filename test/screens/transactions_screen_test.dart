import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/transactions_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('TransactionsScreen', () {
    testWidgets('shows empty state when month has no transactions', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(TransactionsScreen(controller: c)),
      );
      await tester.pump();

      expect(find.text('No transactions in November 2026'), findsOneWidget);
    });

    testWidgets('filters by type, category, search text, and deletes entries', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;
      final int transportId =
          c.categories.firstWhere((e) => e.name == 'Transport').id!;

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.income,
            amountCents: 300000,
            date: DateTime(2026, 11, 1),
            note: 'Paycheck',
            createdAtMs: 1,
          ),
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 2500,
            categoryId: foodId,
            date: DateTime(2026, 11, 10),
            note: 'Coffee beans',
            paymentMethod: PaymentMethod.upi,
            createdAtMs: 2,
          ),
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1500,
            categoryId: transportId,
            date: DateTime(2026, 11, 12),
            note: 'Subway pass',
            paymentMethod: PaymentMethod.card,
            createdAtMs: 3,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(TransactionsScreen(controller: c)),
      );
      await tester.pump();

      expect(find.text('Paycheck'), findsOneWidget);
      expect(find.text('Coffee beans'), findsOneWidget);
      expect(find.text('Subway pass'), findsOneWidget);

      // Filter to Income only
      await tester.tap(find.text('Income'));
      await tester.pump();
      expect(find.text('Paycheck'), findsOneWidget);
      expect(find.text('Coffee beans'), findsNothing);

      // Filter to Expenses -> Food
      await tester.tap(find.text('Expenses'));
      await tester.pump();
      await tester.tap(find.text('Food'));
      await tester.pump();
      expect(find.text('Coffee beans'), findsOneWidget);
      expect(find.text('Subway pass'), findsNothing);

      // Search by note
      await tester.tap(find.text('All'));
      await tester.tap(find.text('Food')); // deselect Food chip
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('transactions_search_field')),
        'Subway',
      );
      await tester.pump();
      expect(find.text('Subway pass'), findsOneWidget);
      expect(find.text('Coffee beans'), findsNothing);

      // Delete visible entry
      await tester.tap(find.byTooltip('Delete transaction'));
      await tester.pump();
      await tester.tap(find.text('Delete'));
      await pumpRealAsync(tester, until: () => c.monthTransactions.length == 2);

      expect(c.monthTransactions.length, 2);
    });
  });
}
