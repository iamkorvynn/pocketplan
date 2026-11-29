import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/category_transactions_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('CategoryTransactionsScreen', () {
    testWidgets('lists category expenses and supports editing and deleting', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final BudgetCategory food = c.categories.firstWhere(
        (BudgetCategory cat) => cat.name == 'Food',
      );
      final BudgetCategory transport = c.categories.firstWhere(
        (BudgetCategory cat) => cat.name == 'Transport',
      );

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 3500,
            categoryId: food.id,
            date: DateTime(2026, 11, 20),
            note: 'Dinner out',
            createdAtMs: 100,
          ),
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 1200,
            categoryId: transport.id,
            date: DateTime(2026, 11, 20),
            note: 'Bus ticket',
            createdAtMs: 200,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(
          CategoryTransactionsScreen(controller: c, categoryId: food.id!),
        ),
      );
      await tester.pump();

      expect(find.text('Food'), findsNWidgets(2)); // AppBar + progress tile
      expect(find.text('Dinner out'), findsOneWidget);
      expect(find.text('Bus ticket'), findsNothing);

      // Delete the Food transaction
      await tester.tap(find.byTooltip('Delete transaction'));
      await tester.pump();
      expect(find.text('Delete transaction?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await pumpRealAsync(
        tester,
        until: () => c.transactionsForCategoryInSelectedMonth(food.id!).isEmpty,
      );

      expect(find.text('No Food expenses'), findsOneWidget);
    });
  });
}
