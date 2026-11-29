import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/payment_method.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/transaction_form_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';
import 'package:pocketplan/widgets/category_selector.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('TransactionFormScreen', () {
    testWidgets('validates scrolled amount field and adds an expense transaction', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(TransactionFormScreen(controller: c)),
      );
      await tester.pump();

      // Scroll down to Save button so Amount field is scrolled upward,
      // verifying SingleChildScrollView + Column still validates it.
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_save_button')));
      await tester.pump();

      expect(find.text('Enter an amount'), findsOneWidget);
      expect(c.monthTransactions, isEmpty);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, 300),
      );
      await tester.pump();
      await tester.enterText(find.byKey(const Key('tx_amount_field')), '42.50');
      await tester.pump();
      await tester.tap(find.text('Transport'));
      await tester.pump();

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      await tester.enterText(find.byKey(const Key('tx_note_field')), 'Cab ride');
      await tester.pump();
      await tester.tap(find.text('Card'));
      await tester.pump();

      await tester.tap(find.byKey(const Key('tx_save_button')));
      await pumpRealAsync(tester, until: () => c.monthTransactions.isNotEmpty);

      expect(c.monthTransactions.length, 1);
      final BudgetTransaction saved = c.monthTransactions.first;
      expect(saved.type, TransactionType.expense);
      expect(saved.amountCents, 4250);
      expect(saved.note, 'Cab ride');
      expect(saved.paymentMethod, PaymentMethod.card);
      expect(c.categoryById(saved.categoryId)?.name, 'Transport');
    });

    testWidgets('hides category selector for income and saves income entry', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(TransactionFormScreen(controller: c)),
      );
      await tester.pump();

      expect(find.byType(CategorySelector), findsOneWidget);
      await tester.tap(find.text('Income'));
      await tester.pump();
      expect(find.byType(CategorySelector), findsNothing);

      await tester.enterText(find.byKey(const Key('tx_amount_field')), '1500');
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_save_button')));
      await pumpRealAsync(tester, until: () => c.monthTransactions.isNotEmpty);

      expect(c.monthTransactions.length, 1);
      expect(c.monthTransactions.first.type, TransactionType.income);
      expect(c.monthTransactions.first.amountCents, 150000);
      expect(c.monthTransactions.first.categoryId, isNull);
    });

    testWidgets('edits an existing transaction', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      final BudgetTransaction? existing = await tester.runAsync(
        () => c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 2000,
            categoryId: c.categories.first.id,
            date: DateTime(2026, 11, 20),
            note: 'Lunch',
            createdAtMs: 100,
          ),
        ),
      );

      await tester.pumpWidget(
        wrapWithTestApp(
          TransactionFormScreen(controller: c, existing: existing),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byKey(const Key('tx_amount_field')), '25.00');
      await tester.pump();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_save_button')));
      await pumpRealAsync(
        tester,
        until: () => c.monthTransactions.first.amountCents == 2500,
      );
      expect(c.monthTransactions.first.amountCents, 2500);
    });

    testWidgets('deletes an existing transaction after confirmation', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      final BudgetTransaction? existing = await tester.runAsync(
        () => c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 2000,
            categoryId: c.categories.first.id,
            date: DateTime(2026, 11, 20),
            note: 'Lunch',
            createdAtMs: 100,
          ),
        ),
      );

      await tester.pumpWidget(
        wrapWithTestApp(
          TransactionFormScreen(controller: c, existing: existing),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('tx_form_delete_button')));
      await tester.pump();
      expect(find.text('Delete transaction?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await pumpRealAsync(tester, until: () => c.monthTransactions.isEmpty);
      expect(c.monthTransactions, isEmpty);
    });
  });
}
