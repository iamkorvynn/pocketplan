import 'package:flutter_test/flutter_test.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/category_transactions_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('CategoryTransactionsScreen edge cases', () {
    testWidgets('shows fallback message when category id does not exist', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(
          CategoryTransactionsScreen(controller: c, categoryId: 9999),
        ),
      );
      await tester.pump();

      expect(find.text('Category no longer exists.'), findsOneWidget);
    });

    testWidgets('cancelling delete dialog retains category transaction', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final BudgetCategory food = c.categories.firstWhere((e) => e.name == 'Food');

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 2200,
            categoryId: food.id,
            date: DateTime(2026, 11, 15),
            note: 'Snacks',
            createdAtMs: 1,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(
          CategoryTransactionsScreen(controller: c, categoryId: food.id!),
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Delete transaction'));
      await tester.pump();
      expect(find.text('Delete transaction?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      expect(find.text('Snacks'), findsOneWidget);
      expect(c.transactionsForCategoryInSelectedMonth(food.id!).length, 1);
    });
  });
}
