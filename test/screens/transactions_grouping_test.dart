import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/transactions_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  testWidgets('TransactionsScreen groups transactions under distinct date headers', (
    WidgetTester tester,
  ) async {
    final env = await createWidgetTestController(tester);
    final PocketPlanController c = env.controller;
    final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

    await tester.runAsync(() async {
      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 1200,
          categoryId: foodId,
          date: DateTime(2026, 11, 29),
          note: 'Coffee',
          createdAtMs: 1,
        ),
      );
      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 1800,
          categoryId: foodId,
          date: DateTime(2026, 11, 29),
          note: 'Lunch',
          createdAtMs: 2,
        ),
      );
      await c.addTransaction(
        BudgetTransaction(
          type: TransactionType.expense,
          amountCents: 2500,
          categoryId: foodId,
          date: DateTime(2026, 11, 28),
          note: 'Dinner',
          createdAtMs: 3,
        ),
      );
    });

    await tester.pumpWidget(
      wrapWithTestApp(TransactionsScreen(controller: c)),
    );
    await tester.pump();

    // Two transactions on Nov 29 share one date header; Nov 28 gets its own.
    expect(find.text('Sun, 29 Nov'), findsOneWidget);
    expect(find.text('Sat, 28 Nov'), findsOneWidget);
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Dinner'), findsOneWidget);
  });
}
