import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/transactions_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('TransactionsScreen month navigation', () {
    testWidgets('switches months and returns via Today button', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final int foodId = c.categories.firstWhere((e) => e.name == 'Food').id!;

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1500,
            categoryId: foodId,
            date: DateTime(2026, 10, 20),
            note: 'October coffee',
            createdAtMs: 1,
          ),
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 2500,
            categoryId: foodId,
            date: DateTime(2026, 11, 20),
            note: 'November lunch',
            createdAtMs: 2,
          ),
        );
      });

      await tester.pumpWidget(wrapWithTestApp(TransactionsScreen(controller: c)));
      await tester.pump();
      expect(find.text('November lunch'), findsOneWidget);
      expect(find.text('October coffee'), findsNothing);

      await tester.tap(find.byKey(const Key('month_prev_button')));
      await pumpRealAsync(
        tester,
        until: () => c.selectedMonthKey == '2026-10',
      );
      expect(find.text('October coffee'), findsOneWidget);
      expect(find.text('November lunch'), findsNothing);

      await tester.tap(find.byKey(const Key('month_today_button')));
      await pumpRealAsync(
        tester,
        until: () => c.selectedMonthKey == '2026-11',
      );
      expect(find.text('November lunch'), findsOneWidget);
    });
  });
}
