import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocketplan/models/budget_transaction.dart';
import 'package:pocketplan/models/category.dart';
import 'package:pocketplan/models/transaction_type.dart';
import 'package:pocketplan/screens/categories_screen.dart';
import 'package:pocketplan/services/pocket_plan_controller.dart';

import '../helpers/test_app_harness.dart';

void main() {
  group('CategoriesScreen breakdown', () {
    testWidgets('shows empty state when no expenses logged', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;

      await tester.pumpWidget(
        wrapWithTestApp(CategoriesScreen(controller: c)),
      );
      await tester.pump();

      expect(find.text('No spending in November 2026'), findsOneWidget);
    });

    testWidgets('shows breakdown share bars and drills into category transactions', (
      WidgetTester tester,
    ) async {
      final env = await createWidgetTestController(tester);
      final PocketPlanController c = env.controller;
      final BudgetCategory food = c.categories.firstWhere((e) => e.name == 'Food');
      final BudgetCategory rent =
          c.categories.firstWhere((e) => e.name == 'Rent & Housing');

      await tester.runAsync(() async {
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 30000,
            categoryId: food.id,
            date: DateTime(2026, 11, 5),
            note: 'Groceries',
            createdAtMs: 1,
          ),
        );
        await c.addTransaction(
          BudgetTransaction(
            type: TransactionType.expense,
            amountCents: 70000,
            categoryId: rent.id,
            date: DateTime(2026, 11, 1),
            note: 'Monthly rent',
            createdAtMs: 2,
          ),
        );
      });

      await tester.pumpWidget(
        wrapWithTestApp(CategoriesScreen(controller: c)),
      );
      await tester.pump();

      expect(find.text('Total Spent: ₹1,000.00'), findsOneWidget);
      expect(find.text('1 entry • 70% of total'), findsOneWidget);
      expect(find.text('1 entry • 30% of total'), findsOneWidget);

      await tester.tap(find.text('Food'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Monthly rent'), findsNothing);
    });
  });
}
